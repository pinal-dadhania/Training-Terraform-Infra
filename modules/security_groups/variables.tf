variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "environment" {
  description = "The environment for the security groups (e.g., dev, staging, prod)."
  type        = string
  
  
}