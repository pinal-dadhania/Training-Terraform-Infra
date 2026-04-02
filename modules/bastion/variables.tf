variable "environment" {
  description = "The environment for the bastion host (e.g., dev, staging, prod)"
  type        = string
  
}

variable "bastion_instance_type" {
  description = "The instance type for the bastion host"
  type        = string
  default     = "t3.micro"
  
}

variable "public_subnet_id" {
  description = "The ID of the public subnet where the bastion host will be deployed"
  type        = string
}

variable "bastion_security_group_id" {
  description = "The ID of the security group to associate with the bastion host"
  type        = string          
  
}
variable "key_pair_name" {
  description = "The name of the key pair to use for SSH access to the bastion host"
  type        = string
}