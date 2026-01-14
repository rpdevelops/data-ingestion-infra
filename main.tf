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
}

# CloudWatch Module
module "cloudwatch" {
  source = "./modules/cloudwatch"

  project_name       = var.project_name
  log_retention_days = var.cloudwatch_log_retention_days
  dlq_name           = "${var.project_name}-job-dlq"
  sqs_queue_name     = "${var.project_name}-job-queue"
}
