# -----------------------------------------------------------------------------
# Environment-Specific Values for Stable-Dev Environment
# -----------------------------------------------------------------------------
# Purpose:
#   - Provides concrete values for variables defined in variables.tf for stable-dev environment
#   - Used for main branch promotion in Dev AWS account with deeper checks
#   - Trusts test and prod accounts for ECR image access
#

region                    = "us-east-1"
env_name                  = "stable-dev"
vpc_cidr                  = "10.0.0.0/23"
dsv_on_prem_cidr          = "120.61.198.10/32"
bucket_name               = "fair-stable-dev-plant001-data"
repository_names          = ["lambda-api-1"]
trusted_accounts          = ["123456789012", "987654321098"] # Test and Prod account IDs for ECR trust
enable_flow_log           = true
log_retention             = 30
target_execution_role_arn = "arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole"
lambda_service_versions = {
  "lambda-api-1" = "22b8d17c"
}