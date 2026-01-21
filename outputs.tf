# Network Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.network.private_subnet_ids
}

# RDS Outputs
output "database_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.db_instance_endpoint
}

output "database_url" {
  description = "Database connection URL (without password)"
  value       = module.rds.database_url
  sensitive   = true
}

# S3 Outputs
output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.s3.bucket_name
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.s3.bucket_arn
}

# SQS Outputs
output "sqs_queue_url" {
  description = "SQS queue URL"
  value       = module.sqs.queue_url
}

output "sqs_queue_arn" {
  description = "SQS queue ARN"
  value       = module.sqs.queue_arn
}

output "sqs_dlq_url" {
  description = "SQS Dead Letter Queue URL"
  value       = module.sqs.dlq_url
}

# Cognito Outputs
output "cognito_user_pool_id" {
  description = "Cognito User Pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_user_pool_client_id" {
  description = "Cognito User Pool Client ID"
  value       = module.cognito.user_pool_client_id
}

output "cognito_identity_pool_id" {
  description = "Cognito Identity Pool ID"
  value       = module.cognito.identity_pool_id
}

output "cognito_authenticated_role_arn" {
  description = "IAM role ARN for authenticated users (uploader role)"
  value       = module.cognito.authenticated_role_arn
}

# Database connection info for local development
output "database_connection_info" {
  description = "Database connection information for local development"
  value = {
    endpoint = module.rds.db_instance_endpoint
    port     = module.rds.db_instance_port
    database = module.rds.database_name
    username = var.db_master_username
  }
  sensitive = true
}

# Environment variables template for local development
output "local_development_env_vars" {
  description = "Environment variables for local development"
  value = {
    AWS_REGION                        = var.aws_region
    CSV_BUCKET_NAME                   = module.s3.bucket_name
    SQS_QUEUE_URL                     = module.sqs.queue_url
    COGNITO_USER_POOL_ID              = module.cognito.user_pool_id
    COGNITO_CLIENT_ID                 = module.cognito.user_pool_client_id
    COGNITO_REGION                    = var.aws_region
    DATABASE_ENDPOINT                 = module.rds.db_instance_endpoint
    DATABASE_NAME                     = module.rds.database_name
    DATABASE_URL_TEMPLATE             = "postgresql://dbadmin:g5fJT9LwsopDbR3MwRnaf3LV@${module.rds.db_instance_endpoint}/${module.rds.database_name}"
    NEXT_PUBLIC_COGNITO_USER_POOL_ID  = module.cognito.user_pool_id
    NEXT_PUBLIC_COGNITO_CLIENT_ID     = module.cognito.user_pool_client_id
    NEXT_PUBLIC_COGNITO_REGION        = var.aws_region
    NEXT_PUBLIC_API_URL               = "http://localhost:8000"
  }
  sensitive = false
}

# ECR Outputs (when enabled)
output "ecr_api_repository_url" {
  description = "ECR repository URL for API"
  value       = var.enable_ecr ? module.ecr[0].api_repository_url : null
}

output "ecr_worker_repository_url" {
  description = "ECR repository URL for Worker"
  value       = var.enable_ecr ? module.ecr[0].worker_repository_url : null
}

output "ecr_frontend_repository_url" {
  description = "ECR repository URL for Frontend"
  value       = var.enable_ecr ? module.ecr[0].frontend_repository_url : null
}

# ECS Outputs (when enabled)
output "ecs_cluster_id" {
  description = "ECS Cluster ID"
  value       = var.enable_ecs ? module.ecs[0].cluster_id : null
}

output "ecs_cluster_arn" {
  description = "ECS Cluster ARN"
  value       = var.enable_ecs ? module.ecs[0].cluster_arn : null
}

output "ecs_api_service_id" {
  description = "API ECS Service ID"
  value       = var.enable_ecs ? module.ecs[0].api_service_id : null
}

output "ecs_worker_service_id" {
  description = "Worker ECS Service ID"
  value       = var.enable_ecs ? module.ecs[0].worker_service_id : null
}

output "ecs_frontend_service_id" {
  description = "Frontend ECS Service ID"
  value       = var.enable_ecs ? module.ecs[0].frontend_service_id : null
}

# Secrets Manager Outputs
output "database_url_secret_arn" {
  description = "ARN of the database URL secret in Secrets Manager"
  value       = aws_secretsmanager_secret.database_url.arn
  sensitive   = true
}

output "database_url_secret_name" {
  description = "Name of the database URL secret in Secrets Manager"
  value       = aws_secretsmanager_secret.database_url.name
}

# ECS Service Names (for getting public IPs)
output "ecs_api_service_name" {
  description = "API ECS Service name (use this to get public IPs via AWS CLI)"
  value       = var.enable_ecs ? module.ecs[0].api_service_name : null
}

output "ecs_frontend_service_name" {
  description = "Frontend ECS Service name (use this to get public IPs via AWS CLI)"
  value       = var.enable_ecs ? module.ecs[0].frontend_service_name : null
}

# ALB Outputs (when enabled)
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = var.enable_ecs && var.enable_alb ? module.alb[0].alb_dns_name : null
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = var.enable_ecs && var.enable_alb ? module.alb[0].alb_zone_id : null
}
