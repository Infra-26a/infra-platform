terraform {
  backend "s3" {
    bucket              = "infra-tfstate-740869215034"
    key                 = "resources/non-prod/dev/dev-us-east-1/networking/terraform.tfstate" # different key from bootstrap
    region              = "us-east-1"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["740869215034"]
  }
}