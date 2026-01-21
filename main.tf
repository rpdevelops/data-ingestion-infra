terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Network Module
module "network" {
  source = "./modules/network"

  project_name          = var.project_name
  vpc_cidr              = var.vpc_cidr
  public_subnet_cidrs   = var.public_subnet_cidrs
  private_subnet_cidrs  = var.private_subnet_cidrs
  availability_zones    = data.aws_availability_zones.available.names
  enable_nat_gateway    = var.enable_nat_gateway
  local_development_cidrs = var.local_development_cidrs
}

# RDS Module
module "rds" {
  source = "./modules/rds"

  project_name       = var.project_name
  subnet_ids         = module.network.public_subnet_ids
  security_group_id  = module.network.rds_security_group_id

  database_name    = var.database_name
  master_username  = var.db_master_username
  master_password  = var.db_master_password
  instance_class   = var.db_instance_class
  engine_version    = var.db_engine_version
  allocated_storage = var.db_allocated_storage
  backup_retention_period = var.db_backup_retention_period

  skip_final_snapshot = var.skip_final_snapshot
  deletion_protection  = var.deletion_protection
  multi_az            = var.multi_az
  publicly_accessible = var.db_publicly_accessible
}

# S3 Module
module "s3" {
  source = "./modules/s3"

  project_name         = var.project_name
  bucket_name          = var.s3_bucket_name

  enable_versioning        = var.s3_enable_versioning
  enable_lifecycle_cleanup = var.s3_enable_lifecycle_cleanup
  lifecycle_expiration_days = var.s3_lifecycle_expiration_days
}

# SQS Module
module "sqs" {
  source = "./modules/sqs"

  project_name                = var.project_name
  visibility_timeout_seconds  = var.sqs_visibility_timeout_seconds
  max_receive_count           = var.sqs_max_receive_count
}

# Cognito Module
module "cognito" {
  source = "./modules/cognito"

  project_name   = var.project_name
  callback_urls  = var.cognito_callback_urls
  logout_urls    = var.cognito_logout_urls
  s3_bucket_arn  = module.s3.bucket_arn
}

# IAM Module
module "iam" {
  source = "./modules/iam"

  project_name           = var.project_name
  s3_bucket_arn          = module.s3.bucket_arn
  sqs_queue_arn          = module.sqs.queue_arn
  cognito_user_pool_arn  = module.cognito.user_pool_arn
  secrets_manager_arns   = var.enable_ecs ? [aws_secretsmanager_secret.database_url.arn] : []

  depends_on = [aws_secretsmanager_secret.database_url]
}

# CloudWatch Module
module "cloudwatch" {
  source = "./modules/cloudwatch"

  project_name       = var.project_name
  log_retention_days = var.cloudwatch_log_retention_days
  dlq_name           = "${var.project_name}-job-dlq"
  sqs_queue_name     = "${var.project_name}-job-queue"
}

# AWS Secrets Manager - Database URL
resource "aws_secretsmanager_secret" "database_url" {
  name        = "${var.project_name}/database-url"
  description = "Database connection URL with credentials for ${var.project_name}"

  tags = {
    Name = "${var.project_name}-database-url-secret"
  }
}

resource "aws_secretsmanager_secret_version" "database_url" {
  secret_id = aws_secretsmanager_secret.database_url.id
  secret_string = jsonencode({
    DATABASE_URL = "postgresql://${var.db_master_username}:${var.db_master_password}@${module.rds.db_instance_endpoint}/${module.rds.database_name}"
  })

  depends_on = [module.rds]
}

# ECR Module (optional - for AWS deployment)
module "ecr" {
  count  = var.enable_ecr ? 1 : 0
  source = "./modules/ecr"

  project_name = var.project_name
}

# ECS Module (optional - for AWS deployment)
module "ecs" {
  count  = var.enable_ecs ? 1 : 0
  source = "./modules/ecs"

  project_name          = var.project_name
  aws_region            = var.aws_region
  public_subnet_ids     = module.network.public_subnet_ids
  private_subnet_ids    = module.network.private_subnet_ids
  api_security_group_id = module.network.api_security_group_id
  worker_security_group_id = module.network.worker_security_group_id

  task_execution_role_arn = module.iam.ecs_task_execution_role_arn
  api_task_role_arn       = module.iam.api_task_role_arn
  worker_task_role_arn    = module.iam.worker_task_role_arn

  api_log_group_name    = module.cloudwatch.api_log_group_name
  worker_log_group_name = module.cloudwatch.worker_log_group_name
  frontend_log_group_name = module.cloudwatch.frontend_log_group_name

  api_image     = module.ecr[0].api_repository_url
  api_image_tag = var.api_image_tag
  api_cpu       = var.api_cpu
  api_memory    = var.api_memory
  api_container_port = var.api_container_port
  api_desired_count  = var.api_desired_count

  worker_image     = module.ecr[0].worker_repository_url
  worker_image_tag = var.worker_image_tag
  worker_cpu       = var.worker_cpu
  worker_memory    = var.worker_memory
  worker_desired_count = var.worker_desired_count

  frontend_image     = module.ecr[0].frontend_repository_url
  frontend_image_tag = var.frontend_image_tag
  frontend_cpu       = var.frontend_cpu
  frontend_memory    = var.frontend_memory
  frontend_container_port = var.frontend_container_port
  frontend_desired_count  = var.frontend_desired_count

  enable_container_insights = var.enable_container_insights

  api_environment_vars = [
    { name = "AWS_REGION", value = var.aws_region },
    { name = "CSV_BUCKET_NAME", value = module.s3.bucket_name },
    { name = "SQS_QUEUE_URL", value = module.sqs.queue_url },
    { name = "COGNITO_USER_POOL_ID", value = module.cognito.user_pool_id },
    { name = "COGNITO_CLIENT_ID", value = module.cognito.user_pool_client_id },
    { name = "COGNITO_REGION", value = var.aws_region },
    { name = "DATABASE_ENDPOINT", value = module.rds.db_instance_endpoint },
    { name = "DATABASE_NAME", value = module.rds.database_name },
    { name = "ALLOWED_GROUP", value = "uploader" },
  ]

  worker_environment_vars = [
    { name = "AWS_REGION", value = var.aws_region },
    { name = "CSV_BUCKET_NAME", value = module.s3.bucket_name },
    { name = "SQS_QUEUE_URL", value = module.sqs.queue_url },
    { name = "DATABASE_ENDPOINT", value = module.rds.db_instance_endpoint },
    { name = "DATABASE_NAME", value = module.rds.database_name },
  ]

  frontend_environment_vars = [
    # Server-side variables (used by server-side code)
    { name = "COGNITO_USER_POOL_ID", value = module.cognito.user_pool_id },
    { name = "COGNITO_CLIENT_ID", value = module.cognito.user_pool_client_id },
    { name = "COGNITO_REGION", value = var.aws_region },
    # Client-side variables (exposed to browser via NEXT_PUBLIC_ prefix)
    { name = "NEXT_PUBLIC_COGNITO_USER_POOL_ID", value = module.cognito.user_pool_id },
    { name = "NEXT_PUBLIC_COGNITO_CLIENT_ID", value = module.cognito.user_pool_client_id },
    { name = "NEXT_PUBLIC_COGNITO_REGION", value = var.aws_region },
    { name = "NEXT_PUBLIC_API_URL", value = "https://api.rpdevelops.online" },
  ]

  # Secrets from AWS Secrets Manager
  api_secrets = [
    {
      name      = "DATABASE_URL"
      valueFrom = "${aws_secretsmanager_secret.database_url.arn}:DATABASE_URL::"
    }
  ]

  worker_secrets = [
    {
      name      = "DATABASE_URL"
      valueFrom = "${aws_secretsmanager_secret.database_url.arn}:DATABASE_URL::"
    }
  ]

  api_target_group_arn      = var.enable_ecs && var.enable_alb ? module.alb[0].api_target_group_arn : ""
  frontend_target_group_arn = var.enable_ecs && var.enable_alb ? module.alb[0].frontend_target_group_arn : ""

  depends_on = [
    module.ecr,
    module.cloudwatch,
    module.iam,
    module.network,
    module.rds,
    module.s3,
    module.sqs,
    module.cognito,
    aws_secretsmanager_secret_version.database_url
  ]
}

# ALB Module (optional - for load balancing)
module "alb" {
  count  = var.enable_ecs && var.enable_alb ? 1 : 0
  source = "./modules/alb"

  project_name          = var.project_name
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id
  api_container_port    = var.api_container_port
  frontend_container_port = var.frontend_container_port
  certificate_arn       = var.acm_certificate_arn

  depends_on = [
    module.network
  ]
}
