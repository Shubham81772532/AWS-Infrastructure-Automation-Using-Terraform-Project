#module for vpc
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr_block      = var.vpc_cidr_block
  public_subnet_cidr  = var.public_subnet_cidr
  private_subnet_cidr = var.private_subnet_cidr
  availability_zones   = var.availability_zones
}

module "alb" {
  source = "./modules/alb"

  vpc_id           = module.vpc.vpc_id   # ✅ correct
  public_subnet_ids = module.vpc.public_subnet_ids

  alb_name    = var.alb_name
  environment = var.environment
  project     = var.project
}


#module for ecs cluster
module "ecs" {
  source = "./modules/ECS"
  private_subnet_ids = module.vpc.private_subnet_ids
  target_group_arn   = module.alb.target_group_arn
  ecs_cluster_name = "my-ecs-cluster"
  db_endpoint      = module.rdb.db_endpoint
  db_username      = var.db_username
  alb_sg_id = module.alb.alb_security_group_id
  vpc_id = module.vpc.vpc_id   


}


#module for RDS
module "rdb" {
  source = "./modules/RDB"
  db_subnet_group_name = "my-db-subnet-group" 
  vpc_id     = module.vpc.vpc_id    
  subnet_ids = module.vpc.private_subnet_ids
  ecs_sg_id  = module.ecs.ecs_sg_id  

  db_username = var.db_username
  db_password = var.db_password
}


