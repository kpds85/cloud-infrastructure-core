# -----------------------------------------------------------------------------
# Backend Configuration (Template)
# -----------------------------------------------------------------------------
# Purpose:
#   - Defines where Terraform state is stored for this environment.
#   - Prevents accidental overlap between dev, test, and prod states.
#   - Real values are injected at runtime via CI/CD variables or local setup.
#
#
# Example:
#   terraform init -backend-config=backend.tfvars
#
# -----------------------------------------------------------------------------

bucket         = "fair-dev-tf-state-bucket"
key            = "environments/dev/terraform.tfstate"
region         = "us-east-1"
#dynamodb_table = "fair-dev-tf-lock-table"
use_lockfile   = true
encrypt        = true
