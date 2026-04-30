# -----------------------------------------------------------------------------
# RDS Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provisions an AWS RDS instance (PostgreSQL/MySQL) for storing car damage info.
#   - Creates subnet groups and security groups for controlled access.
#
# Responsibilities:
#   - Define DB instance parameters (engine, version, size, storage).
#   - Attach to private subnets within the VPC.
#   - Restrict access via security group (only Lambda can connect).
#
# Integration:
#   - Secrets Manager stores DB credentials (username/password).
#   - Lambda retrieves DB credentials securely at runtime.
#   - Outputs DB endpoint and port for use in other modules.

resource "aws_db_instance" "this" {
  identifier        = "plant-db-${var.env}"
  allocated_storage = 20
  engine            = "mysql"
  engine_version    = "8.0"
  instance_class    = "db.t3.micro"
  db_name           = "plantdata"
  username          = "admin"
  password          = var.db_password # Injected from secrets module

  storage_encrypted = true
  kms_key_id        = var.kms_key_arn # Encrypts the disk


  # Networking - This is the key for your VPC setup to use multi az and security groups
  db_subnet_group_name   = var.db_subnet_group_name
  vpc_security_group_ids = [var.rds_sg_id]
  skip_final_snapshot    = true
  publicly_accessible    = false # Keeps it private!
}