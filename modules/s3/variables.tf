variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "bucket_name" {
  description = "S3 bucket name for CSV files"
  type        = string
}


variable "enable_versioning" {
  description = "Enable S3 versioning"
  type        = bool
  default     = false
}

variable "enable_lifecycle_cleanup" {
  description = "Enable lifecycle cleanup rules (for dev)"
  type        = bool
  default     = false
}

variable "lifecycle_expiration_days" {
  description = "Days before objects expire (if lifecycle enabled)"
  type        = number
  default     = 30
}
