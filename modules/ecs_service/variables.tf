variable "service_name" {
  description = "The name of the ECS service."
  type        = string
  
}

variable "ecs_task_cpu" {
  description = "The number of CPU units used by the task."
  type        = string
  
}

variable "ecs_task_memory" {
  description = "The amount of memory (in MiB) used by the task."
  type        = string
  
}

variable "ecs_task_execution_role_arn" {
  description = "The ARN of the IAM role that the ECS task will use for execution."
  type        = string
  
}
variable "ecs_container_name" {
  description = "The name of the container in the ECS task."
  type        = string
  
}

variable "ecs_container_image" {
  description = "The Docker image to use for the container in the ECS task."
  type        = string
  
}

variable "ecs_container_port" {
  description = "The port number on which the container will listen."
  type        = number
  default = 3000
  
}

variable "ecs_cluster_id" {
  description = "The ID of the ECS cluster where the service will be deployed."
  type        = string  
  
}

variable "desired_count" {
  description = "The number of desired tasks to run in the ECS service."
  type        = number
  default = 1
}

variable "subnet_ids" {
  description = "A list of subnet IDs for the ECS service to use."
  type        = list(string)
  
}

variable "security_group_ids" {
  description = "A list of security group IDs for the ECS service to use."
  type        = list(string)
  
}
variable "target_group_arn" {
  description = "The ARN of the target group to associate with the ECS service."
  type        = string
  
}

variable "log_group_name" {
  description = "The name of the CloudWatch log group for ECS task logs."
  type        = string
}

variable "aws_region" {
  description = "The AWS region where the ECS service will be deployed."
  type        = string
  
}

variable "ecs_task_role_arn" {
  description = "The ARN of the IAM role that the ECS task will use for its role."
  type        = string
}

variable "enable_cpu_scaling" {
  default = false
}
variable "cpu_target_value" {
  default = 70
}

variable "max_capacity" {
  default = 5
}
variable "min_capacity" {
  default = 1
}
variable "ecs_cluster_name" {
  description = "The name of the ECS cluster where the service will be deployed."
  type        = string  
  
}

variable "enable_request_scaling" {
  default = false

}

variable "request_target_value" {
  default = 100
}

variable "alb_resource_label" {
  type = string
  description = "The ARN of the load balancer to associate with the ECS service."
}


#------------------------------ECS Service for Node.js App---------------------------------

variable "db_host" {
  description = "RDS endpoint"
  type        = string
  default     = null  
}

variable "secret_arn" {
  description = "Secrets Manager ARN"
  type        = string
  default     = null  
}

variable "ecs_task_role_name" {
  description = "The name of the IAM role that the ECS task will use for its role."
  type        = string
}

