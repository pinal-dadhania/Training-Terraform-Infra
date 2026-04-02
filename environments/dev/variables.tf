variable "environment" {
  description = "The environment for this deployment (e.g., dev, staging, prod)."
  type        = string
  
}

variable "db_password" {
  description = "The password for the RDS database."
  type        = string
  sensitive = true
  
}

variable "aws_region" {
  description = "The AWS region where the infrastructure will be deployed."
  type        = string
  
}

# variable "db_host" {}
# variable "secret_arn" {}