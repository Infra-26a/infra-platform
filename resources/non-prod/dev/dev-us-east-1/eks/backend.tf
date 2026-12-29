terraform {
  backend "s3" {
    bucket       = "infra-tfstate-740869215034"
    key          = "resources/non-prod/dev/dev-us-east-1/eks/terraform.tfstate" # its own state, separate from networking
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}