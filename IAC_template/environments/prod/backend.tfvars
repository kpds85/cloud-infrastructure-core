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

bucket         = "fair-prod-tf-state-bucket"
key            = "environments/prod/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "fair-prod-tf-lock-table"
encrypt        = true