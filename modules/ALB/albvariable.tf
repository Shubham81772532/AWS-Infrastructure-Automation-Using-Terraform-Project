#varible in alb module
variable alb_name {
  type        = string
    description = "Name of the Application Load Balancer"
  }

variable environment {
  type        = string
  description = "Environment (e.g., dev, prod)"
}

variable project {
  type        = string
  description = "Project name for tagging"
}

variable "vpc_id" {
  description = "VPC ID for ALB"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for ALB"
  type        = list(string)
}
