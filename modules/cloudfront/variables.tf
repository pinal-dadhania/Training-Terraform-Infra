variable "environment" {
  description = "The environment for which the CloudFront distribution is being created (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"
  
}

variable "domain_name" {
  description = "Main domain name"
  type        = string
}

variable "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer to be used as the origin for the CloudFront distribution."
  type        = string
}   

variable "acm_certificate_arn" {
  description = "The ARN of the ACM certificate to be used for HTTPS support in the CloudFront distribution."
  type        = string
}

variable "s3_bucket" {
  description = "The name of the S3 bucket to be used as an origin for the CloudFront distribution."
  type        = string
}

variable "enable_logging" {
  type    = bool
  default = false
}

variable "logging_bucket" {
  type    = string
  default = ""
}