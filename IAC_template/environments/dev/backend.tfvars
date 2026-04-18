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

bucket         = "dev-terraform-state-bucket"
key            = "environments/dev/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "dev-terraform-lock-table"
encrypt        = true
