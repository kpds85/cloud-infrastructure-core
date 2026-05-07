#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.

variable "vpc_cidr" { type = string }
variable "env" { type = string }
variable "dsv_on_prem_cidr" { type = string }
variable "aws_region" { type = string }
variable "enable_flow_log" {
  description = "Whether to enable VPC Flow Logs"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Number of days to keep logs in CloudWatch"
  type        = number
  default     = 7
}

