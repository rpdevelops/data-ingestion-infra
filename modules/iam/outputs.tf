output "ecs_task_execution_role_arn" {
  description = "ECS Task Execution Role ARN"
  value       = aws_iam_role.ecs_task_execution.arn
}

output "api_task_role_arn" {
  description = "API Task Role ARN"
  value       = aws_iam_role.api_task.arn
}

output "worker_task_role_arn" {
  description = "Worker Task Role ARN"
  value       = aws_iam_role.worker_task.arn
}
