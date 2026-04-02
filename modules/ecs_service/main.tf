#---------------------------------------ECS Task Definition---------------------------------------
resource "aws_ecs_task_definition" "ECS_task" {
  family                   = var.service_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.ecs_task_cpu
  memory                   = var.ecs_task_memory

  execution_role_arn = var.ecs_task_execution_role_arn  
  task_role_arn      = var.ecs_task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.ecs_container_name
      image     = var.ecs_container_image
      essential = true
      portMappings = [
        {
          containerPort = var.ecs_container_port
          hostPort      = var.ecs_container_port
          protocol      = "tcp"
        }
      ]

      environment = var.db_host != null ? [
        {
          name  = "DB_HOST"
          value = var.db_host
        }
      ] : null

      secrets = var.secret_arn != null ? [
        {
          name      = "DB_USERNAME"
          valueFrom = "${var.secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${var.secret_arn}:password::"
        }
      ] : null

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = var.log_group_name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = var.service_name
        }
      }
    }
  ])
}

#---------------------------------------ECS Service---------------------------------------

resource "aws_ecs_service" "ECS_service" {
  name            = var.service_name
  cluster         = var.ecs_cluster_id
  task_definition = aws_ecs_task_definition.ECS_task.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  network_configuration {
    subnets         = var.subnet_ids
    security_groups = var.security_group_ids
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name = var.ecs_container_name
    container_port = var.ecs_container_port
  }

  depends_on = [ aws_ecs_task_definition.ECS_task ]
}

#---------------------------------------Auto Scaling Target---------------------------------------

resource "aws_appautoscaling_target" "ECS_scaling_target" {
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${var.ecs_cluster_name}/${var.service_name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

#---------------------------------------CPU based Auto Scaling Policy---------------------------------------

resource "aws_appautoscaling_policy" "cpu_scaling_policy" {
  count = var.enable_cpu_scaling ? 1 : 0

  name               = "${var.service_name}-cpu-scaling-policy"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ECS_scaling_target.resource_id
  scalable_dimension = aws_appautoscaling_target.ECS_scaling_target.scalable_dimension
  service_namespace  = aws_appautoscaling_target.ECS_scaling_target.service_namespace

  target_tracking_scaling_policy_configuration {
    target_value       = var.cpu_target_value
    scale_in_cooldown  = 60
    scale_out_cooldown = 60

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}

#---------------------------------------ALB Request based Auto Scaling Policy---------------------------------------

# resource "aws_appautoscaling_policy" "request_scaling_policy" {
#   count = var.enable_request_scaling ? 1 : 0

#   name               = "${var.service_name}-request-scaling-policy"
#   policy_type        = "TargetTrackingScaling"
#   resource_id        = aws_appautoscaling_target.ECS_scaling_target.resource_id
#   scalable_dimension = aws_appautoscaling_target.ECS_scaling_target.scalable_dimension
#   service_namespace  = aws_appautoscaling_target.ECS_scaling_target.service_namespace

#   target_tracking_scaling_policy_configuration {
#     target_value       = var.request_target_value
#     scale_in_cooldown  = 60
#     scale_out_cooldown = 60

#     predefined_metric_specification {
#       predefined_metric_type = "ALBRequestCountPerTarget"
#       resource_label        =  var.alb_resource_label
#     }
#   }
# }

#---------------------------------------IAM Policy---------------------------------------

resource "aws_iam_role_policy" "ecs_secret_policy" {
  name = "${var.service_name}-secret-policy"
  role = var.ecs_task_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = "*"
      }
    ]
  })
}