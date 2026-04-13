#Variables for VPC and Subnets
variable "vpc_cidr_block" {}
variable "public_subnet_cidr" {}
variable "private_subnet_cidr" {}
variable "availability_zones" {
  type = list(string)
}

#alb variables
variable "alb_name" {}
variable "environment" {}
variable "project" {}

#Variables for RDS
variable "db_username" {}
variable "db_password" {
  sensitive = true
}