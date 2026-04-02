variable "cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  
}

variable "name" {
  description = "The name of the VPC"
  type        = string
  
}

variable "public_subnets" {
  description = "A list of CIDR blocks for the public subnets"
  type        = list(string)
  
}

variable "azs" {
  description = "A list of availability zones for the subnets"
  type        = list(string)
  
}

variable "private_app_subnets" {
  description = "A list of CIDR blocks for the private application subnets"
  type        = list(string)
  
}

variable "private_db_subnets" {
  description = "A list of CIDR blocks for the private database subnets"
  type        = list(string)
  
}