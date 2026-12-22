provider "aws" {
  region = "ap-south-2"
}

resource "aws_vpc" "charan_example" {
  cidr_block = "10.0.0.0/16"
  instance_tenancy = "default"
  enable_dns_hostnames = "true"
  tags = {
    Name = "Charan_vpc"
  }
}

