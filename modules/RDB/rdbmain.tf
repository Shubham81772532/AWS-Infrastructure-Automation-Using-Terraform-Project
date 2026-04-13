resource "aws_db_subnet_group" "main" {
  name       = var.db_subnet_group_name
  subnet_ids = var.subnet_ids

  tags = {
    Name = var.db_subnet_group_name
  }
}

resource "aws_db_instance" "main" {
  identifier              = "my-postgres-db"

  engine                  = "postgres"
  engine_version          = "15"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20

  db_name                 = "mydb"
  username                = var.db_username
  password                = var.db_password  # use secrets later

  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]

  publicly_accessible     = false   # PRIVATE DB
  multi_az                = true    # High availability

  backup_retention_period = 7       # automated backups

  monitoring_interval     = 0      # enhanced monitoring
  performance_insights_enabled = true

  skip_final_snapshot     = true

  tags = {
    Name = "postgres-db"
  }
}

