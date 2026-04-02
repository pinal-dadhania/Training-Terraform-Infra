
module "vpc" {

  source = "../../modules/vpc"

  name = "dev-vpc"
  cidr_block = "10.0.0.0/16"

  azs = [
    "ap-south-1a",
    "ap-south-1b"
  ]

  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_app_subnets = [
    "10.0.3.0/24",
    "10.0.4.0/24"
  ]

  private_db_subnets = [
    "10.0.5.0/24",
    "10.0.6.0/24"
  ]
}


#------------------------------Security Groups---------------------------------

module "security_groups" {
  source = "../../modules/security_groups"
  vpc_id = module.vpc.vpc_id
  environment = var.environment
}

#------------------------------Bastion Host---------------------------------

module "bastion" {
  source = "../../modules/bastion"

  public_subnet_id = module.vpc.public_subnet_ids[0]
  bastion_security_group_id = module.security_groups.bastion_sg_id
  key_pair_name = "${var.environment}-bastion-keypair"
  environment = var.environment
}

#------------------------------ALB---------------------------------
module "alb" {
  source = "../../modules/alb"

  environment = var.environment
  
  public_alb_sg_id = module.security_groups.public_alb_sg_id
  #internal_alb_sg_id = module.security_groups.internal_alb_sg_id
  
  public_subnet_ids = module.vpc.public_subnet_ids
  private_subnets_ids = module.vpc.private_app_subnet_ids
  
  vpc_id = module.vpc.vpc_id
  acm_certificate_arn = module.acm.certificate_arn
}

#------------------------------ECR---------------------------------
module "ecr" {
  source = "../../modules/ecr"

  repository_names = ["nginx", "nodejs-app"]
}

#------------------------------ECS Cluster---------------------------------
module "ecs_cluster" {
  source = "../../modules/ecs_cluster"

  cluster_name = "dev-ecs-cluster"
  container_insights = "enabled"
  aws_region = var.aws_region
  nodejs_container_image = "${module.ecr.repository_url["nodejs-app"]}:latest"
  # nginx_container_image = "${module.ecr.repository_url["nginx"]}:latest"
}

#------------------------------ECS Service for Nginx---------------------------------
# module "nginx_service" {
#   source = "../../modules/ecs_service"

#   service_name = "dev-nginx-service"

#   ecs_task_cpu = 256
#   ecs_task_memory = 512

#   ecs_task_execution_role_arn = module.ecs_cluster.ecs_task_execution_role_arn
#   ecs_task_role_arn = module.ecs_cluster.ecs_task_role_arn
#   ecs_task_role_name = module.ecs_cluster.ecs_task_role_name

#   ecs_container_name = "dev-nginx-container"
#   ecs_container_image = "${module.ecr.repository_url["nginx"]}:latest"
#   ecs_container_port = 80

#   ecs_cluster_id = module.ecs_cluster.cluster_id
#   ecs_cluster_name = module.ecs_cluster.cluster_name

#   desired_count = 2

#   subnet_ids = module.vpc.public_subnet_ids
#   security_group_ids = [module.security_groups.nginx_sg_id]

#   target_group_arn = module.alb.nginx_tg_arn

#   log_group_name = module.ecs_cluster.log_group_name
#   aws_region = var.aws_region

#   min_capacity = 2
#   max_capacity = 6

#   enable_request_scaling = true
#   request_target_value = 100

#   alb_resource_label = module.alb.nginx_alb_resource_label
  
# }

#------------------------------ECS Service for Node.js App---------------------------------
module "nodejs_app_service" {
  source = "../../modules/ecs_service"

  service_name = "dev-nodejs-app-service"

  ecs_task_cpu = 256
  ecs_task_memory = 512

  ecs_task_role_arn = module.ecs_cluster.ecs_task_role_arn
  ecs_task_role_name = module.ecs_cluster.ecs_task_role_name
  ecs_task_execution_role_arn = module.ecs_cluster.ecs_task_execution_role_arn

  ecs_container_name = "dev-nodejs-app-container"
  ecs_container_image = "${module.ecr.repository_url["nodejs-app"]}:latest"
  ecs_container_port = 3000

  ecs_cluster_id = module.ecs_cluster.cluster_id
  ecs_cluster_name = module.ecs_cluster.cluster_name

  desired_count = 2

  subnet_ids = module.vpc.private_app_subnet_ids
  security_group_ids = [module.security_groups.nodejs_app_sg_id]

  log_group_name = module.ecs_cluster.log_group_name
  target_group_arn = module.alb.nodejs_app_tg_arn

  aws_region = var.aws_region

  db_host   = module.rds.rds_endpoint
  secret_arn = module.secrets_manager.secret_arn

  min_capacity = 2
  max_capacity = 6

  enable_cpu_scaling = true
  cpu_target_value = 70

  alb_resource_label = module.alb.nodejs_app_alb_resource_label
}

#------------------------------RDS---------------------------------
module "rds" {
  source = "../../modules/rds"

  db_subnet_group_name = "${var.environment}-db-subnet-group"

  db_instance_identifier = "${var.environment}-mysql"

  allocated_storage = 20
  storage_type      = "gp3"

  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  db_name  = "appdb"
  username = "admin"
  password = var.db_password

  db_subnet_ids = module.vpc.private_db_subnet_ids
  vpc_security_group_ids = [module.security_groups.rds_sg_id]
}

#------------------------------CloudFront---------------------------------
module "cloudfront" {
  source = "../../modules/cloudfront"

  s3_bucket = module.s3_static_site.bucket_name
  alb_dns_name = module.alb.alb_dns_name
  domain_name = module.route53.domain_name
  acm_certificate_arn = module.acm.certificate_arn
}

#------------------------------Route 53---------------------------------

module "route53" {
  source = "../../modules/route53"
  domain_name = "dev.example.com"
  cloudfront_domain_name = module.cloudfront.cloudfront_domain_name
  cloudfront_zone_id = module.cloudfront.cloudfront_zone_id

}

#-----------------------------------S3 Static Site-----------------------------------

module "s3_static_site" {
  source      = "../../modules/s3_static_site"
  bucket_name = "dev-static-site-bucket"
}