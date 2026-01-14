variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "callback_urls" {
  description = "OAuth callback URLs"
  type        = list(string)
  default     = ["http://localhost:3000"]
}

variable "logout_urls" {
  description = "OAuth logout URLs"
  type        = list(string)
  default     = ["http://localhost:3000"]
}

variable "s3_bucket_arn" {
  description = "S3 bucket ARN for uploader role policy"
  type        = string
}
