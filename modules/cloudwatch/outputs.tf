output "api_log_group_name" {
  description = "CloudWatch log group name for API"
  value       = aws_cloudwatch_log_group.api.name
}

output "worker_log_group_name" {
  description = "CloudWatch log group name for Worker"
  value       = aws_cloudwatch_log_group.worker.name
}

output "frontend_log_group_name" {
  description = "CloudWatch log group name for Frontend"
  value       = aws_cloudwatch_log_group.frontend.name
}
