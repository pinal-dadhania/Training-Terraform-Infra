variable "environment" {
  description = "The environment for which the secrets are being created (e.g., dev, staging, prod)."
  type        = string
  
}

variable "db_username" {
  description = "The username for the database credentials to be stored in AWS Secrets Manager."
  type        = string
  
}

variable "db_password" {
  description = "The password for the database credentials to be stored in AWS Secrets Manager."
  type        = string
  sensitive   = true
  
}