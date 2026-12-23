# Get available availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Select the first two availability zones
locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
}

# Create VPC
resource "aws_vpc" "techfest" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "TechFest-VPC"
  }
}

# Create two public subnets
resource "aws_subnet" "public" {
  count                   = 2
  vpc_id                  = aws_vpc.techfest.id
  cidr_block              = count.index == 0 ? "10.0.1.0/24" : "10.0.2.0/24"
  availability_zone       = local.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "TechFest-Public-Subnet-${count.index + 1}"
  }
}

# Create Internet Gateway
resource "aws_internet_gateway" "techfest" {
  vpc_id = aws_vpc.techfest.id

  tags = {
    Name = "TechFest-IGW"
  }
}

# Create public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.techfest.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.techfest.id
  }

  tags = {
    Name = "TechFest-Public-Route-Table"
  }
}

# Associate route table with both subnets
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}