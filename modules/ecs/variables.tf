variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for ECS services"
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for ECS services"
  type        = list(string)
}

variable "api_security_group_id" {
  description = "Security group ID for API service"
  type        = string
}

variable "worker_security_group_id" {
  description = "Security group ID for Worker service"
  type        = string
}

variable "task_execution_role_arn" {
  description = "ECS Task Execution Role ARN"
  type        = string
}

variable "api_task_role_arn" {
  description = "API Task Role ARN"
  type        = string
}

variable "worker_task_role_arn" {
  description = "Worker Task Role ARN"
  type        = string
}

variable "api_log_group_name" {
  description = "CloudWatch log group name for API"
  type        = string
}

variable "worker_log_group_name" {
  description = "CloudWatch log group name for Worker"
  type        = string
}

variable "frontend_log_group_name" {
  description = "CloudWatch log group name for Frontend"
  type        = string
}

# API Configuration
variable "api_image" {
  description = "ECR image URI for API"
  type        = string
}

variable "api_image_tag" {
  description = "Image tag for API"
  type        = string
  default     = "latest"
}

variable "api_cpu" {
  description = "CPU units for API (256, 512, 1024, etc.)"
  type        = number
  default     = 256
}

variable "api_memory" {
  description = "Memory for API in MB"
  type        = number
  default     = 512
}

variable "api_container_port" {
  description = "Container port for API"
  type        = number
  default     = 8000
}

variable "api_desired_count" {
  description = "Desired number of API tasks"
  type        = number
  default     = 1
}

variable "api_environment_vars" {
  description = "Environment variables for API"
  type        = list(map(string))
  default     = []
}

variable "api_secrets" {
  description = "Secrets for API (from Secrets Manager or SSM)"
  type        = list(map(string))
  default     = []
}

# Worker Configuration
variable "worker_image" {
  description = "ECR image URI for Worker"
  type        = string
}

variable "worker_image_tag" {
  description = "Image tag for Worker"
  type        = string
  default     = "latest"
}

variable "worker_cpu" {
  description = "CPU units for Worker (256, 512, 1024, etc.)"
  type        = number
  default     = 256
}

variable "worker_memory" {
  description = "Memory for Worker in MB"
  type        = number
  default     = 512
}

variable "worker_desired_count" {
  description = "Desired number of Worker tasks"
  type        = number
  default     = 1
}

variable "worker_environment_vars" {
  description = "Environment variables for Worker"
  type        = list(map(string))
  default     = []
}

variable "worker_secrets" {
  description = "Secrets for Worker (from Secrets Manager or SSM)"
  type        = list(map(string))
  default     = []
}

# Frontend Configuration
variable "frontend_image" {
  description = "ECR image URI for Frontend"
  type        = string
}

variable "frontend_image_tag" {
  description = "Image tag for Frontend"
  type        = string
  default     = "latest"
}

variable "frontend_cpu" {
  description = "CPU units for Frontend (256, 512, 1024, etc.)"
  type        = number
  default     = 256
}

variable "frontend_memory" {
  description = "Memory for Frontend in MB"
  type        = number
  default     = 512
}

variable "frontend_container_port" {
  description = "Container port for Frontend"
  type        = number
  default     = 3000
}

variable "frontend_desired_count" {
  description = "Desired number of Frontend tasks"
  type        = number
  default     = 1
}

variable "frontend_environment_vars" {
  description = "Environment variables for Frontend"
  type        = list(map(string))
  default     = []
}

variable "enable_container_insights" {
  description = "Enable CloudWatch Container Insights"
  type        = bool
  default     = false
}

variable "api_target_group_arn" {
  description = "Target group ARN for API service"
  type        = string
  default     = ""
}

variable "frontend_target_group_arn" {
  description = "Target group ARN for Frontend service"
  type        = string
  default     = ""
}
