environment = "dev"
account_id  = "740869215034"
region      = "us-east-1"

vpc_cidr = "10.10.0.0/16"
azs      = ["us-east-1a", "us-east-1b", "us-east-1c"]

public_subnet_cidrs  = ["10.10.0.0/22", "10.10.4.0/22", "10.10.8.0/22"]
private_subnet_cidrs = ["10.10.32.0/19", "10.10.64.0/19", "10.10.96.0/19"]