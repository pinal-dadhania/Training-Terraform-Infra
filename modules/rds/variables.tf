variable "db_subnet_group_name" {
  description = "The name of the DB subnet group."
  type        = string  
  
}

variable "db_subnet_ids" {
  description = "A list of DB subnet IDs to be associated with the DB subnet group."
  type        = list(string)  
}

variable "db_instance_identifier" {
  description = "The name of the RDS instance."
  type        = string
  default     = "mysql-db"  
}

variable "allocated_storage" {
  description = "The allocated storage in gigabytes (GB) for the RDS instance."
  type        = number  
  default     = 20
}

variable "storage_type" {
  description = "The storage type to be associated with the RDS instance."
  type        = string  
  default     = "gp2"
}

variable "engine" {
  description = "The database engine to be used for the RDS instance."
  type        = string  
  default     = "mysql"
}

variable "engine_version" {
  description = "The version of the database engine to be used for the RDS instance."
  type        = string  
  default     = "8.0"
}

variable "instance_class" {
  description = "The instance class to be used for the RDS instance."
  type        = string  
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "The name of the database to create when the RDS instance is created."
  type        = string  
  default     = "mydb"
}

variable "username" {
  description = "The master username for the RDS instance."
  type        = string  
  default     = "admin"
}

variable "password" {
  description = "The master password for the RDS instance."
  type        = string  
  default     = "password123"
}

variable "vpc_security_group_ids" {
  description = "A list of VPC security group IDs to be associated with the RDS instance."
  type        = list(string)  
}

