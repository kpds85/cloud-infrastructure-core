# -----------------------------------------------------------------------------
# Secrets Manager Module
# -----------------------------------------------------------------------------
# Purpose:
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