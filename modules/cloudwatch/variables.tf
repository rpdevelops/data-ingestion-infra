variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days (not used, kept for compatibility)"
  type        = number
  default     = 7
}

variable "dlq_name" {
  description = "Dead Letter Queue name"
  type        = string
}

variable "sqs_queue_name" {
  description = "SQS queue name"
  type        = string
}
