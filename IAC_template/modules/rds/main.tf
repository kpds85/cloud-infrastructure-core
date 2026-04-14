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