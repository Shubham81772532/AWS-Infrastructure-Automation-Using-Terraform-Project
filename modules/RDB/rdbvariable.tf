variable "db_subnet_group_name" {
  description = "Name of the DB subnet group"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for RDS"
  type        = list(string)
}

variable "db_username" {
  description = "Username for the RDS database"
  type        = string
}
variable "db_password" {
  description = "Password for the RDS database"
  type        = string
  sensitive   = true
}
variable "vpc_id" {}
variable "ecs_sg_id" {}



