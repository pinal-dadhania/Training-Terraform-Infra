variable "name" {
  description = "The name of the ALB."
  type        = string
  default = "application-load-balancer"
}

variable "environment" {
  description = "The environment for the ALB (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
}

variable "public_alb_sg_id" {
  description = "The security group ID for the public ALB."
  type        = string
}

# variable "internal_alb_sg_id" {
#   description = "The security group ID for the internal ALB."
#   type        = string
# }

variable "public_subnet_ids" {
  description = "A list of public subnet IDs to associate with the ALB."
  type        = list(string)
}

variable "private_subnets_ids" {
  description = "A list of private subnet IDs to associate with the internal ALB."
  type        = list(string)
}

variable "vpc_id" {
  description = "The VPC ID where the ALB will be deployed."
  type        = string
}

variable "acm_certificate_arn" {
  description = "The ARN of the ACM certificate for HTTPS listener."
  type        = string
  
}

