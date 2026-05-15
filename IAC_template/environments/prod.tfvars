# -----------------------------------------------------------------------------
# Environment-Specific Values for Prod Environment
# -----------------------------------------------------------------------------
# Purpose:
#   - Provides concrete values for variables defined in variables.tf for prod environment
#   - Used for release tags in Prod AWS account with production config
#

region                    = "us-east-1"
env_name                  = "prod"
vpc_cidr                  = "10.0.0.0/23"
dsv_on_prem_cidr          = "120.61.198.10/32"
bucket_name               = "fair-prod-plant001-data"
repository_names          = ["lambda-api-1"]
enable_flow_log           = true
log_retention             = 90
target_execution_role_arn = "arn:aws:iam::987654321098:role/FAIRIACTerraformExecutionRole"
lambda_service_versions = {
  "lambda-api-1" = "22b8d17c"
}