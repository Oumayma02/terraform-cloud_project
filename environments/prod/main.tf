data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}

module "network" {
  source = "../../modules/network"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
  tags               = local.common_tags
}

module "storage" {
  source = "../../modules/storage"

  project_name  = var.project_name
  environment   = var.environment
  create_bucket = var.create_app_bucket
  tags          = local.common_tags
}

module "security" {
  source = "../../modules/security"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.network.vpc_id
  app_port     = 80
  db_port      = 3306

  create_instance_role           = var.create_instance_role
  existing_instance_profile_name = var.existing_instance_profile_name
  app_bucket_arn                 = module.storage.bucket_arn
  tags                           = local.common_tags
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  app_port              = 80
  certificate_arn       = var.certificate_arn
  tags                  = local.common_tags
}

module "compute" {
  source = "../../modules/compute"

  project_name              = var.project_name
  environment               = var.environment
  private_subnet_ids        = module.network.app_subnet_ids
  app_security_group_id     = module.security.app_security_group_id
  target_group_arn          = module.load_balancer.target_group_arn
  iam_instance_profile_name = module.security.instance_profile_name

  instance_type    = var.instance_type
  min_size         = var.min_size
  desired_capacity = var.desired_capacity
  max_size         = var.max_size
  tags             = local.common_tags

  # The S3 gateway endpoint must exist before instances boot and run dnf.
  depends_on = [module.network]
}

module "database" {
  source = "../../modules/database"

  project_name               = var.project_name
  environment                = var.environment
  database_subnet_ids        = module.network.database_subnet_ids
  database_security_group_id = module.security.database_security_group_id

  db_instance_class = var.db_instance_class
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  multi_az          = var.db_multi_az
  allocated_storage = 20
  tags              = local.common_tags
}
