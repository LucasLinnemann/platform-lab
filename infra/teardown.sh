#!/usr/bin/env bash
# Session close: remove everything the cluster made in AWS, then destroy.
# Run from the repo root with AWS_PROFILE set:  ./infra/teardown.sh
set -euo pipefail

REGION="us-east-1"
CLUSTER="platform-lab"

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
CONTEXT="arn:aws:eks:${REGION}:${ACCOUNT_ID}:cluster/${CLUSTER}"

# Load balancers the controller made for this cluster (it tags each one).
cluster_load_balancers() {
  aws resourcegroupstaggingapi get-resources --region "$REGION" \
    --resource-type-filters elasticloadbalancing:loadbalancer \
    --tag-filters "Key=elbv2.k8s.aws/cluster,Values=${CLUSTER}" \
    --query 'ResourceTagMappingList[].ResourceARN' --output text
}

if aws eks describe-cluster --name "$CLUSTER" --region "$REGION" >/dev/null 2>&1; then
  # 1. Stop Argo CD first. Its self-heal puts back anything deleted from
  #    the cluster, so an Ingress deleted while it runs comes straight back
  #    and its load balancer is left behind after the destroy.
  echo "Stopping Argo CD so it cannot re-create what is deleted next..."
  kubectl --context "$CONTEXT" -n argocd scale statefulset \
    -l app.kubernetes.io/name=argocd-application-controller --replicas=0
  kubectl --context "$CONTEXT" -n argocd scale deployment \
    -l app.kubernetes.io/name=argocd-applicationset-controller --replicas=0
  kubectl --context "$CONTEXT" -n argocd wait pod \
    -l app.kubernetes.io/name=argocd-application-controller \
    --for=delete --timeout=120s
  # 1b. Delete the ExternalSecrets, then the secret store, while the secrets
  #     operator is still running. Each carries a finalizer only the operator
  #     clears; once the operator is gone the delete would wait forever.
  if kubectl --context "$CONTEXT" get crd externalsecrets.external-secrets.io >/dev/null 2>&1; then
    echo "Deleting ExternalSecrets and the secret store..."
    kubectl --context "$CONTEXT" delete externalsecrets.external-secrets.io \
      --all --all-namespaces --timeout=120s
    kubectl --context "$CONTEXT" delete clustersecretstores.external-secrets.io \
      --all --timeout=120s
  fi
  
  # 2. Delete the Ingresses. The load balancer controller is still running,
  #    so it removes each load balancer before the delete returns.
  echo "Deleting Ingresses..."
  kubectl --context "$CONTEXT" delete ingress --all --all-namespaces --timeout=300s

  # 3. Do not start the destroy until AWS agrees the load balancers are gone.
  echo "Waiting for the cluster's load balancers to go..."
  for _ in $(seq 1 30); do
    [ -z "$(cluster_load_balancers)" ] && break
    sleep 10
  done
  if [ -n "$(cluster_load_balancers)" ]; then
    echo "A load balancer for ${CLUSTER} still exists. Stopping before the destroy:" >&2
    cluster_load_balancers >&2
    exit 1
  fi
else
  echo "No cluster named ${CLUSTER}; skipping the Kubernetes steps."
fi

# 4. Destroy the nodes first, on their own. Everything installed on the
#    cluster (the Helm releases) goes with them.
echo "Destroying the node group..."
terraform -chdir=infra/sandbox destroy -target=module.eks.aws_eks_node_group.this

# 5. A busy node takes extra network cards from the VPC CNI. They can outlive
#    the node, and one leftover card blocks the subnet and VPC deletes.
#    Terraform did not make them, so remove them here.
VPC_ID="$(aws ec2 describe-vpcs --region "$REGION" \
  --filters "Name=tag:Name,Values=${CLUSTER}" \
  --query 'Vpcs[0].VpcId' --output text)"

if [ "$VPC_ID" != "None" ]; then
  echo "Removing leftover node network cards..."
  for _ in 1 2 3; do
    for eni in $(aws ec2 describe-network-interfaces --region "$REGION" \
      --filters "Name=vpc-id,Values=${VPC_ID}" "Name=status,Values=available" \
                "Name=description,Values=aws-K8S-*" \
      --query 'NetworkInterfaces[].NetworkInterfaceId' --output text); do
      echo "  deleting ${eni}"
      aws ec2 delete-network-interface --region "$REGION" --network-interface-id "$eni"
    done
    sleep 10
  done
fi

# 6. Now nothing outside Terraform is left in the VPC.
terraform -chdir=infra/sandbox destroy
