# VPC ID, used by other teams to place their resources in our network
output "vpc_id" {
  value = aws_vpc.this.id
}

# IDs of all three public subnets
output "public_subnet_ids" {
  value = values(aws_subnet.public)[*].id
}

# IDs of all three private subnets
output "private_subnet_ids" {
  value = values(aws_subnet.private)[*].id
}