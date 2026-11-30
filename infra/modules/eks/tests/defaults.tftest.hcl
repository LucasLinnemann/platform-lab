provider "aws" {
  region = "us-east-1"
}

variables {
  cluster_name       = "test"
  kubernetes_version = "1.37"
}

run "plan_with_defaults" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2
    error_message = "The module must create exactly two public subnets."
  }

  assert {
    condition     = aws_subnet.public[0].cidr_block == "10.40.0.0/20"
    error_message = "The first subnet should be the first /20 of the default range."
  }

  assert {
    condition     = aws_eks_node_group.this.scaling_config[0].desired_size == 2
    error_message = "The default node count should be 2."
  }
}
