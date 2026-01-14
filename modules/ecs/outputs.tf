output "cluster_id" {
  description = "ECS Cluster ID"
  value       = aws_ecs_cluster.main.id
}

output "cluster_arn" {
  description = "ECS Cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "api_service_id" {
  description = "API ECS Service ID"
  value       = aws_ecs_service.api.id
}

output "worker_service_id" {
  description = "Worker ECS Service ID"
  value       = aws_ecs_service.worker.id
}

output "frontend_service_id" {
  description = "Frontend ECS Service ID"
  value       = aws_ecs_service.frontend.id
}
