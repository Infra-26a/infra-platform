terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Work only in the dev account
provider "aws" {
  region              = "us-east-1"
  allowed_account_ids = ["740869215034"]

  default_tags {
    tags = {
      Project     = "infra-platform"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

# Creates the state bucket for dev
module "state_bucket" {
  source      = "../../modules/state-bucket"
  bucket_name = "infra-tfstate-740869215034" # account ID makes the name unique
}

output "bucket_name" {
  value = module.state_bucket.bucket_name
}