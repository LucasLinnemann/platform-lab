# The AWS Load Balancer Controller is installed here, not by Argo CD.
# Its chart generates its own webhook certificate. A Helm install keeps
# that certificate between runs; a GitOps render makes a new one each
# time, and the webhooks stop trusting the controller.
resource "helm_release" "lb_controller" {
  name      = "aws-load-balancer-controller"
  namespace = "kube-system"

  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  version    = "3.6.3"

  set = [
    { name = "clusterName", value = module.eks.cluster_name },
    { name = "region", value = "us-east-1" },
    { name = "vpcId", value = module.eks.vpc_id },
    { name = "serviceAccount.name", value = "aws-load-balancer-controller" },
  ]

  depends_on = [module.eks]
}