environment = "dev"
region      = "us-east-1"

vpc_cidr = "10.10.0.0/16"

# Public subnets: 10.10.101, 102, 103
public_subnets = {
  "us-east-1a" = "10.10.101.0/24"
  "us-east-1b" = "10.10.102.0/24"
  "us-east-1c" = "10.10.103.0/24"
}

# Private subnets: 10.10.201, 202, 204
private_subnets = {
  "us-east-1a" = "10.10.201.0/24"
  "us-east-1b" = "10.10.202.0/24"
  "us-east-1c" = "10.10.204.0/24"
}
