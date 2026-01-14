variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}


variable "visibility_timeout_seconds" {
  description = "Visibility timeout for messages (should be > processing time)"
  type        = number
  default     = 300 # 5 minutes
}

variable "max_receive_count" {
  description = "Maximum number of times a message can be received before moving to DLQ"
  type        = number
  default     = 3
}
