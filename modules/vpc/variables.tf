# Name prefix for all resources, for example "infra-dev"
variable "name" {
  type = string
}

# Address range for the whole VPC, for example "10.10.0.0/16"
variable "vpc_cidr" {
  type = string
}

# Three Availability Zones, so the network survives one zone failing
variable "azs" {
  type = list(string)
}

# Address ranges for public subnets, one per zone
variable "public_subnet_cidrs" {
  type = list(string)
}

# Address ranges for private subnets, one per zone
variable "private_subnet_cidrs" {
  type = list(string)
}