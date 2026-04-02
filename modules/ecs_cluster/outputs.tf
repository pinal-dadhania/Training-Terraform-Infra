output "cluster_id" {
  value = aws_ecs_cluster.ecs_cluster.id
}

output "cluster_arn" {
  value = aws_ecs_cluster.ecs_cluster.arn
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.ecs_logs.name
}

output "ecs_task_execution_role_arn" {
  value = aws_iam_role.ecs_task_execution_role.arn
}

