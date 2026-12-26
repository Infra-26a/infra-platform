# VPC: an isolated network for our environment
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr # address range for the network
  enable_dns_support   = true         # DNS works inside the VPC
  enable_dns_hostnames = true         # servers get DNS names, needed for EKS

  tags = { Name = "${var.name}-vpc" }
}

# Internet Gateway: connects the VPC to the internet
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id # attaches the gateway to our VPC

  tags = { Name = "${var.name}-igw" }
}

# Public subnets: for load balancers that receive traffic from the internet
resource "aws_subnet" "public" {
  for_each = var.public_subnets # one subnet per Availability Zone

  vpc_id                  = aws_vpc.this.id # puts the subnet in our VPC
  availability_zone       = each.key        # zone, for example "us-east-1a"
  cidr_block              = each.value      # address range, for example "10.10.0.0/22"
  map_public_ip_on_launch = true            # servers here get a public IP

  tags = { Name = "${var.name}-public-${each.key}" }
}

# Private subnets: for the backend and databases, not reachable from the internet
resource "aws_subnet" "private" {
  for_each = var.private_subnets # one subnet per Availability Zone

  vpc_id            = aws_vpc.this.id
  availability_zone = each.key
  cidr_block        = each.value

  tags = { Name = "${var.name}-private-${each.key}" }
}

# Public route table: sends internet traffic to the Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"                  # any address outside the VPC
    gateway_id = aws_internet_gateway.this.id # goes through the Internet Gateway
  }

  tags = { Name = "${var.name}-public-rt" }
}

# Private route table: no internet route, traffic stays inside the VPC
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name}-private-rt" }
}

# Connects each public subnet to the public route table
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public # one association per public subnet

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# Connects each private subnet to the private route table
resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private # one association per private subnet

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}