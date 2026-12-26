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
  count = 3 # one subnet per Availability Zone

  vpc_id                  = aws_vpc.this.id                      # puts the subnet in our VPC
  cidr_block              = var.public_subnet_cidrs[count.index] # address range for this subnet
  availability_zone       = var.azs[count.index]                 # zone where the subnet lives
  map_public_ip_on_launch = true                                 # servers here get a public IP

  tags = { Name = "${var.name}-public-${count.index + 1}" }
}

# Private subnets: for the backend and databases, not reachable from the internet
resource "aws_subnet" "private" {
  count = 3 # one subnet per Availability Zone

  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = { Name = "${var.name}-private-${count.index + 1}" }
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
  count = 3

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Connects each private subnet to the private route table
resource "aws_route_table_association" "private" {
  count = 3

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}