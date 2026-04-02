variable "cluster_name" {
  description = "Name of ECS Cluster"
  type        = string
}

variable "container_insights" {
  description = "Enable Container Insights for the ECS Cluster"
  type        = bool
  default     = True
}

# variable "nginx_container_image" {
#   description = "ECR image URI for the Nginx container"
#   type        = string
  
# }

variable "aws_region" {
  description = "AWS region where the ECS cluster will be deployed"
  type        = string  
  
}

variable "nodejs_container_image" {
  description = "ECR image URI for the Node.js application container"
  type        = string  
}