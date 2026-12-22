terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
 
# 1. AWS PROVIDER
 
provider "aws" {
  region = "ca-west-1"
}
 
# 2. VPC
 
resource "aws_vpc" "sai_abhi" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true
 
  tags = {
    Name = "sai_abhi"
  }
}
 
# 3. PUBLIC SUBNET
 
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.sai_abhi.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ca-west-1a"
  map_public_ip_on_launch = true
 
  tags = {
    Name = "Public-Subnet"
  }
}
 
# 4. PRIVATE SUBNET
 
resource "aws_subnet" "private_subnet" {
  vpc_id                  = aws_vpc.sai_abhi.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ca-west-1a"
  map_public_ip_on_launch = false
 
  tags = {
    Name = "Private-Subnet"
  }
}
 
# 5. INTERNET GATEWAY
 
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.sai_abhi.id
 
  tags = {
    Name = "My-IGW"
  }
}
 
# 6. PUBLIC ROUTE TABLE
 
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.sai_abhi.id
 
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
 
  tags = {
    Name = "Public-Route-Table"
  }
}
 
# 7. PUBLIC ROUTE TABLE ASSOCIATION
 
resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}
 
# 8. ELASTIC IP
 
resource "aws_eip" "nat_eip" {
  domain = "vpc"
 
  tags = {
    Name = "NAT-EIP"
  }
}
 
# 9. NAT GATEWAY
 
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id
 
  depends_on = [
    aws_internet_gateway.igw
  ]
 
  tags = {
    Name = "My-NAT-Gateway"
  }
}
 
# 10. PRIVATE ROUTE TABLE
 
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.sai_abhi.id
 
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }
 
  tags = {
    Name = "Private-Route-Table"
  }
}
 
# 11. PRIVATE ROUTE TABLE ASSOCIATION
 
resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}
 
# 12. AMAZON LINUX 2023 AMI
 
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
 
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }
 
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
 
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
 
# 13. PUBLIC EC2 SECURITY GROUP
 
resource "aws_security_group" "public_sg" {
  name        = "public-ec2-sg"
  description = "Security group for public EC2"
  vpc_id      = aws_vpc.sai_abhi.id
 
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "Public-EC2-SG"
  }
}
 
# 14. PRIVATE EC2 SECURITY GROUP
 
resource "aws_security_group" "private_sg" {
  name        = "private-ec2-sg"
  description = "Security group for private EC2"
  vpc_id      = aws_vpc.sai_abhi.id
 
  ingress {
    description     = "SSH from public EC2"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.public_sg.id]
  }
 
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
 
  tags = {
    Name = "Private-EC2-SG"
  }
}
 
# 15. PUBLIC EC2 INSTANCE
 
resource "aws_instance" "public_ec2" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.public_sg.id]
  associate_public_ip_address = true
 
  tags = {
    Name = "Public-EC2"
  }
}
 
# 16. PRIVATE EC2 INSTANCE
 
resource "aws_instance" "private_ec2" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.private_subnet.id
  vpc_security_group_ids      = [aws_security_group.private_sg.id]
  associate_public_ip_address = false
 
  tags = {
    Name = "Private-EC2"
  }
}
 
# 17. OUTPUTS
 
output "vpc_id" {
  value = aws_vpc.sai_abhi.id
}
 
output "public_subnet_id" {
  value = aws_subnet.public_subnet.id
}
 
output "private_subnet_id" {
  value = aws_subnet.private_subnet.id
}
 
output "public_ec2_ip" {
  value = aws_instance.public_ec2.public_ip
}
 
output "private_ec2_ip" {
  value = aws_instance.private_ec2.private_ip
}
 
output "nat_gateway_id" {
  value = aws_nat_gateway.nat.id
}
