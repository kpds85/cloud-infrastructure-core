# -----------------------------------------------------------------------------
# Environment-Specific Values
# -----------------------------------------------------------------------------
# Purpose:
#   - Provides concrete values for variables defined in variables.tf for dev environment
#

region                    = "us-east-1"
env_name                  = "dev"
vpc_cidr                  = "10.0.0.0/23"
dsv_on_prem_cidr          = "120.61.198.10/32"
bucket_name               = "fair-plant001-data"
repository_names          = ["lambda-api-1"]
trusted_accounts          = ["test-account-number", "prod-account-number"]
enable_flow_log           = true
log_retention             = 7
target_execution_role_arn = "arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole"
lambda_service_versions   = { "lambda-api-1" = "v1.0.0" }