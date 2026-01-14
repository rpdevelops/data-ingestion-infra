variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "data-ingestion"
}

variable "environment" {
  description = "Environment name (always prod in this setup)"
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# Network Variables
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

variable "local_development_cidrs" {
  description = "CIDR blocks for local development access to RDS. Format: { 'home' = '1.2.3.4/32', 'office' = '5.6.7.8/32' }"
  type        = map(string)
  default     = {}
}

# RDS Variables
variable "database_name" {
  description = "Name of the database"
  type        = string
  default     = "ingestion_db"
}

variable "db_master_username" {
  description = "Master username for RDS"
  type        = string
  sensitive   = true
}

variable "db_master_password" {
  description = "Master password for RDS"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine_version" {
  description = "PostgreSQL engine version (e.g., 15.14, 16.10, 17.6)"
  type        = string
  default     = "15.14"
}

variable "db_allocated_storage" {
  description = "Initial allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_backup_retention_period" {
  description = "Backup retention period in days (Free Tier: 0-7 days)"
  type        = number
  default     = 1
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "db_publicly_accessible" {
  description = "Enable public accessibility for RDS (needed for local development)"
  type        = bool
  default     = true
}

# S3 Variables
variable "s3_bucket_name" {
  description = "S3 bucket name for CSV files (must be globally unique)"
  type        = string
}

variable "s3_enable_versioning" {
  description = "Enable S3 versioning"
  type        = bool
  default     = true
}

variable "s3_enable_lifecycle_cleanup" {
  description = "Enable S3 lifecycle cleanup rules"
  type        = bool
  default     = false
}

variable "s3_lifecycle_expiration_days" {
  description = "Days before objects expire (if lifecycle enabled)"
  type        = number
  default     = 30
}

# SQS Variables
variable "sqs_visibility_timeout_seconds" {
  description = "Visibility timeout for messages"
  type        = number
  default     = 300
}

variable "sqs_max_receive_count" {
  description = "Maximum receive count before DLQ"
  type        = number
  default     = 3
}

# Cognito Variables
variable "cognito_callback_urls" {
  description = "OAuth callback URLs (include localhost for local development)"
  type        = list(string)
  default     = ["http://localhost:3000", "https://app.rpdevelops.online"]
}

variable "cognito_logout_urls" {
  description = "OAuth logout URLs (include localhost for local development)"
  type        = list(string)
  default     = ["http://localhost:3000", "https://app.rpdevelops.online"]
}

# CloudWatch Variables
variable "cloudwatch_log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}
