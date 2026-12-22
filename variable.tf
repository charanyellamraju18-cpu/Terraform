variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-south-1"
}

variable "availability_zone" {
  description = "Availability zone for both subnets"
  type        = string
  default     = "eu-south-1a"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "public_key_name" {
  description = "Existing AWS EC2 key pair name in eu-south-1, without .pem or .ppk"
  type        = string
  default     = "charan-public"
}

variable "private_key_name" {
  description = "Existing AWS EC2 key pair name in eu-south-1, without .pem or .ppk"
  type        = string
  default     = "charan-private"
}

variable "allowed_ssh_cidr" {
  description = "Your public IPv4 address in CIDR notation, e.g. 203.0.113.10/32"
  type        = string
  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0)) && var.allowed_ssh_cidr != "0.0.0.0/16"
    error_message = "Provide a valid, restricted SSH CIDR; do not use 0.0.0.0/16."
  }
}
