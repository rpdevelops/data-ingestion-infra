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
