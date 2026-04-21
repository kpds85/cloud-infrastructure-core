# -----------------------------------------------------------------------------
# Environment Variables
# -----------------------------------------------------------------------------
# Purpose:
#   - Define dev environment-specific values for modules.
#

variable "region" { default = "us-east-1" }
variable "env_name" {}
variable "vpc_cidr" {}
variable "dsv_on_prem_cidr" {}
variable "bucket_name" {}
variable "db_password" {}
variable "repository_names" { default = [] }
variable "lambda_repo_url" {}
