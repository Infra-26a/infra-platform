# Name prefix for all resources, for example "infra-dev"
variable "name" {
  type = string
}

# Address range for the whole VPC, for example "10.10.0.0/16"
variable "vpc_cidr" {
  type = string
}

# Public subnets: Availability Zone => address range
variable "public_subnets" {
  type = map(string)
}

# Private subnets: Availability Zone => address range
variable "private_subnets" {
  type = map(string)
}