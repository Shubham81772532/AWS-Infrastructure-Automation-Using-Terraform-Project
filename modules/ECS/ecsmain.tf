resource "aws_ecs_cluster" "main" {
  name = var.ecs_cluster_name
}
#create aws iam role for ecs task execution
resource "aws_iam_role" "ecs_execution_role" {
  name = "ecsTaskExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2008-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

# resource "aws_iam_role_policy" "ecs_secrets_policy" {
#   role = aws_iam_role.ecs_execution_role.id

#   policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Action = ["secretsmanager:GetSecretValue"]
#         Resource = var.secret_arn
#       }
#     ]
#   })
# }

resource "aws_iam_role_policy_attachment" "ecs_policy" {
  role       = aws_iam_role.ecs_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}
#create aws ecs task definition

resource "aws_ecs_task_definition" "main" {
  family                   = "my-task"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"

  execution_role_arn = aws_iam_role.ecs_execution_role.arn

  container_definitions = jsonencode([
  {
    name  = "nginx"
    image = "nginx"
    essential = true

    portMappings = [
      {
        containerPort = 80
      }
    ]

    environment = [
      {
        name  = "DB_HOST"
        value = var.db_endpoint
      },
      {
        name  = "DB_PORT"
        value = "5432"
      },
      {
        name  = "DB_NAME"
        value = "mydb"
      },
      {
        name  = "DB_USER"
        value = var.db_username
      }
    ]
  }
])
}

#create aws ecs service
resource "aws_ecs_service" "main" {
  name            = "my-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = 1
  launch_type     = "FARGATE"
 
  network_configuration {
    subnets         = var.private_subnet_ids
    assign_public_ip = false
    security_groups = [aws_security_group.ecs_sg.id]
  }

  load_balancer {
  target_group_arn = var.target_group_arn    
  container_name   = "nginx"
    container_port   = 80
  }

} 

