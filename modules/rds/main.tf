#---------------------------------------DB Subnet Group---------------------------------------
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = var.db_subnet_group_name
  subnet_ids = var.db_subnet_ids

  tags = {
    Name = var.db_subnet_group_name
  }
}

#---------------------------------------RDS Instance---------------------------------------
resource "aws_db_instance" "mysql" {
  identifier              = var.db_instance_identifier
  allocated_storage       = var.allocated_storage
  storage_type            = var.storage_type
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class

  db_name                 = var.db_name
  username                = "admin"
  # password                = var.password

  manage_master_user_password = true


  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids  = var.vpc_security_group_ids

  publicly_accessible = false
  multi_az = true

  storage_encrypted = true

  backup_retention_period = 7
  backup_window = "02:00-03:00"

  monitoring_interval = 60
  performance_insights_enabled = true

  enabled_cloudwatch_logs_exports = [ "error", "general", "slowquery" ]

  delete_automated_backups = true
   skip_final_snapshot     = false
  final_snapshot_identifier = "${var.db_instance_identifier}-final-snapshot"

  tags = {
    Name = var.db_instance_identifier
  }
}
