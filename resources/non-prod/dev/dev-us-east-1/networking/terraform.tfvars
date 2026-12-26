environment = "dev"
account_id  = "740869215034"
region      = "us-east-1"

vpc_cidr = "10.10.0.0/16"

public_subnets = {
  "us-east-1a" = "10.10.0.0/22"
  "us-east-1b" = "10.10.4.0/22"
  "us-east-1c" = "10.10.8.0/22"
}

private_subnets = {
  "us-east-1a" = "10.10.32.0/19"
  "us-east-1b" = "10.10.64.0/19"
  "us-east-1c" = "10.10.96.0/19"
}