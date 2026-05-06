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
variable "repository_names" { default = [] }
variable "trusted_accounts" { default = [] }
variable "log_retention" {
  type    = number
  default = 7
}
variable "enable_flow_log" {
  description = "Whether to enable VPC Flow Logs"
  type        = bool
  default     = false
}
variable "secret_arn" {}
variable "rds_address" {}
variable "target_execution_role_arn" {}

