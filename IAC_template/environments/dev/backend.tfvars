# -----------------------------------------------------------------------------
# Backend Configuration (Template)
# -----------------------------------------------------------------------------
# Purpose:
#   - Defines where Terraform state is stored for this environment.
#   - Prevents accidental overlap between dev, test, and prod states.
#   - Real values are injected at runtime via CI/CD variables or local setup.
#
# Usage:
#   - Copy this file to backend.tfvars and replace placeholders with actuals.
#   - Do not commit backend.tfvars with real values to version control.
#   - CI/CD pipelines generate backend.tfvars dynamically using GitLab variables.
#
# Example:
#   terraform init -backend-config=backend.tfvars
#
# -----------------------------------------------------------------------------

bucket         = "<replace-with-s3-bucket-name-in-tooling-account>"
key            = "<replace-with-state-file-path-in-tooling-account>"
region         = "<replace-with-region-in-tooling-account>"
dynamodb_table = "<replace-with-lock-table-in-tooling-account>"