terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

module "route53" {
  source      = "../../../../../modules/route53"
  domain_name = var.domain_name
}

provider "aws" {
  region              = var.region
  allowed_account_ids = ["740869215034"]

  default_tags {
    tags = {
      Project     = "infra-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}