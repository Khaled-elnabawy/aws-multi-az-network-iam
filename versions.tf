terraform {
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# No access keys anywhere in the code (credentials are never hardcoded)
provider "aws" {
  region = var.aws_region
}
