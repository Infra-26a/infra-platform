terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id] # stops if we are in the wrong account

  default_tags {
    tags = {
      Project     = "infra-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# Builds the network using our shared module
module "vpc" {
  source = "../../../../../modules/vpc" # five folders up, then into modules

  name            = "infra-${var.environment}" # becomes "infra-dev"
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
}