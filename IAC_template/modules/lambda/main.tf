# -----------------------------------------------------------------------------
# Lambda Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Deploys backend application code as an AWS Lambda function.
#   - Acts as the API backend to process car position info and query damage data.
#
# Responsibilities:
#   - Package and deploy Lambda (Docker image or zip).
#   - Configure environment variables (DB secret ARN, DB name).
#   - Attach IAM role with least-privilege access (Secrets Manager + VPC).
#
# Integration:
#   - Reads DB credentials from Secrets Manager.
#   - Connects to RDS via VPC security group.
#   - Invoked by API Gateway routes.