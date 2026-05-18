# -----------------------------------------------------------------------------
# Secrets Manager Module
# -----------------------------------------------------------------------------
# Purpose:
#   - The Vault of all sensitive information
#   - Securely store sensitive information (DB credentials).
#   - Provide controlled access to Lambda via IAM policies.
#
# Responsibilities:
#   - Create AWS Secrets Manager secret for DB credentials.
#   - Manage secret versions for rotation and updates.
#
# Integration:
#   - Lambda execution role includes policy to read this secret.
#   - RDS credentials are injected into the secret at provisioning.
#   - Outputs secret ARN for Lambda environment variables.

# 1. Generate a strong random password
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 2. Create the Secret "Container" .. make sure on destrution we clean up the password manually before recreating (as it will just be marked for deletion and auto removal happens after 7 days) 
resource "aws_secretsmanager_secret" "db_secret" {
  name       = "rds-db-password-${var.env}-v6"
  kms_key_id = aws_kms_key.rds_key.arn # Link to your KMS key
}

# 3. Store the random password inside the container
resource "aws_secretsmanager_secret_version" "db_password_val" {
  secret_id = aws_secretsmanager_secret.db_secret.id
  # Store as JSON so your Lambda can easily parse it
  secret_string = jsonencode({
    username = "admin"
    password = random_password.db_password.result
    host     = var.db_address # Passed from RDS module
    port     = 3306
    db_name  = "plantdata"
  })
}
