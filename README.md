# platform-lab

A practice platform: an EKS cluster built from a hand-written Terraform
module, deployed to by GitOps (Argo CD), with a small FastAPI service as
the workload. GitHub Actions builds the image and pushes it to ECR with
short-lived credentials (OIDC), no stored AWS keys.

## Layout

| Path | What it is |
|---|---|
| `infra/modules/eks/` | Terraform module: network, cluster, nodes, load balancer controller access. Has tests. |
| `infra/foundation/` | One-time account setup: ECR, the GitHub OIDC trust, a cost budget. |
| `infra/sandbox/` | Calls the module to build the cluster and installs Argo CD. |
| `services/hello/` | The FastAPI service, its tests and Dockerfile. |
| `services/postgres/` | Postgres with pgvector for the local cluster. |
| `cluster/` | Local kind cluster and Argo CD settings. |
| `.github/workflows/` | Builds the image on push and updates the config repo. |

## Setup

Nothing account-specific is in this repo. Supply your own values:

1. Set your AWS profile in the shell: `export AWS_PROFILE=your-profile`
2. In `infra/foundation/` and `infra/sandbox/`, copy `backend.hcl.example`
   to `backend.hcl` and set your state bucket, then run
   `terraform init -backend-config=backend.hcl`
3. In `infra/foundation/`, copy `terraform.tfvars.example` to
   `terraform.tfvars` and fill it in.
4. In the GitHub repo, add an Actions secret `AWS_ROLE_ARN` (the role
   the foundation stack creates) and a secret `CONFIG_REPO_DEPLOY_KEY`.
5. In `services/postgres/k8s/`, copy `secret.example.yaml` to
   `secret.yaml` and set a password. `secret.yaml` is git-ignored.
