output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  description = "URL of the cluster's API server."
  value       = aws_eks_cluster.this.endpoint
}

output "vpc_id" {
  description = "ID of the VPC the cluster runs in."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets."
  value       = aws_subnet.public[*].id
}

output "node_role_arn" {
  description = "ARN of the IAM role the worker nodes use."
  value       = aws_iam_role.node.arn
}

output "cluster_ca" {
  description = "Certificate authority of the cluster's API server, base64."
  value       = aws_eks_cluster.this.certificate_authority[0].data
}
