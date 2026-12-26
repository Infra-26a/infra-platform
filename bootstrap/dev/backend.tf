# Stores the bootstrap state in the bucket it created
terraform {
  backend "s3" {
    bucket              = "infra-tfstate-740869215034"
    key                 = "bootstrap/terraform.tfstate"
    region              = "us-east-1"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["740869215034"]
  }
}