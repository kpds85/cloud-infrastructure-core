# -----------------------------------------------------------------------------
# Environment-Specific Values for Staging Environment
# -----------------------------------------------------------------------------
# Purpose:
#   - Provides concrete values for variables defined in variables.tf for staging environment
#   - Used for release-candidate tags in Test AWS account with near-production config
#

region                    = "us-east-1"
env_name                  = "staging"
vpc_cidr                  = "10.0.0.0/23"
dsv_on_prem_cidr          = "120.61.198.10/32"
bucket_name               = "fair-staging-plant001-data"
repository_names          = ["lambda-api-1"]
enable_flow_log           = true
log_retention             = 30
target_execution_role_arn = "arn:aws:iam::123456789012:role/FAIRIACTerraformExecutionRole"
lambda_service_versions = {
  "lambda-api-1" = "22b8d17c"
}