variable "ecs_cluster_name" {
  default = "my-ecs-cluster"
}
variable "db_endpoint" {}
variable "db_username" {}
variable "target_group_arn" {}
variable "private_subnet_ids" {
  type = list(string)
}
variable "alb_sg_id" {}
variable "vpc_id" {
  description = "VPC ID for ECS"
  type        = string
}
 