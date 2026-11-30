variable "cluster_name" {
  description = "Name of the EKS cluster; also the prefix on everything the module makes."
  type        = string
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version, for example 1.34."
  type        = string
}

variable "vpc_cidr" {
  description = "Address range for the cluster's own VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "node_instance_type" {
  description = "EC2 size for the worker nodes."
  type        = string
  default     = "t3.medium"
}

variable "node_count" {
  description = "How many worker nodes to run."
  type        = number
  default     = 2
}
