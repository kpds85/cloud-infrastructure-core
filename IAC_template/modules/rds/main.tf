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
  # --- Core Configuration ---
  identifier        = "plant-db-${var.env}"
  engine            = "mysql"
  engine_version    = "8.0.35"
  instance_class    = "db.t3.micro"
  allocated_storage = 20 # Minimum for general purpose SSD
  storage_type      = "gp3"

  db_name  = "plantdata"
  username = "admin"
  password = var.db_password # Injected from your Secrets module

  # --- Encryption & Security ---
  storage_encrypted = true            # Enable data-at-rest encryption
  kms_key_id        = var.kms_key_arn # Your custom KMS key ARN

  # --- Networking ---
  db_subnet_group_name   = var.db_subnet_group_name # Your multi-AZ subnet group
  vpc_security_group_ids = [var.rds_sg_id]          # Restrict to Lambda access
  publicly_accessible    = false                    # Keep isolated from internet

  # --- Cost & Management Optimization ---
  skip_final_snapshot     = true  # Prevents extra storage costs on destroy
  backup_retention_period = 0     # Set to 0 for POC to avoid backup storage costs
  deletion_protection     = false # Set to true for production to prevent accidental delete
  multi_az                = false # Disable for POC to save 50% on instance costs

  tags = {
    Name        = "plant-db-${var.env}"
    Environment = var.env
    ManagedBy   = "Terraform"
  }
}