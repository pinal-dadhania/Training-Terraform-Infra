variable "enable" {
  description = "Enable ACM module."
  type        = bool
  default     = true 
}

variable "domain_name" {
  description = "domain name for the ACM certificate."
  type        = string  
}

variable "alternative_names" {
  description = "alternative names for the ACM certificate."
  type        = list(string)
  default     = []
}

