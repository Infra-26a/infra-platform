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
  region = var.region

  default_tags {
    tags = {
      Project     = "infra-platform"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# Reads the subnet IDs from the networking state
data "terraform_remote_state" "networking" {
  backend = "s3"

  config = {
    bucket = "infra-tfstate-740869215034"
    key    = "resources/non-prod/dev/dev-us-east-1/networking/terraform.tfstate"
    region = "us-east-1"
  }
}

# Finds our team's SSO admin role (its name ends in a random suffix)
data "aws_iam_roles" "team_admin" {
  name_regex  = "^AWSReservedSSO_AdministratorAccess_"
  path_prefix = "/aws-reserved/sso.amazonaws.com/"

  lifecycle {
    postcondition {
      condition     = length(self.arns) == 1
      error_message = "Expected exactly one SSO AdministratorAccess role in this account."
    }
  }
}

# Builds the cluster using our shared module
module "eks" {
  source = "../../../../../modules/eks" # five folders up, then into modules

  name               = "${var.environment}-eks-${var.region}" # becomes "dev-eks-us-east-1"
  kubernetes_version = var.kubernetes_version

  cluster_subnet_ids = data.terraform_remote_state.networking.outputs.private_subnet_ids
  admin_role_arns    = tolist(data.aws_iam_roles.team_admin.arns)

  node_subnet_ids = slice(data.terraform_remote_state.networking.outputs.public_subnet_ids, 0, 2) # two of our three zones
  instance_type   = var.instance_type
  min_size        = var.min_size
  desired_size    = var.desired_size
  max_size        = var.max_size
}