terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    key          = "platform-lab/foundation.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"


  default_tags {
    tags = {
      Project   = "platform-lab"
      ManagedBy = "terraform"
    }
  }
}
