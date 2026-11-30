module "eks" {
  source = "../modules/eks"

  cluster_name       = "platform-lab"
  kubernetes_version = "1.37"
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
