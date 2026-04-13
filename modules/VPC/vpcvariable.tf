variable "region" {
  type        = string
  default     = "ap-south-1"
  description = "The AWS region"
}

variable "vpc_cidr_block" {
  type        = string
  description = "The CIDR block for the VPC"
}

variable "public_subnet_cidr" {
  type        = string
  description = "The CIDR block for the public subnet"
}

variable "private_subnet_cidr" {
  type        = string
  description = "The CIDR block for the private subnet"
}

variable "availability_zones" {
  type = list(string)
}


