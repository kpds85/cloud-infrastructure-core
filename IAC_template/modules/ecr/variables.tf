#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.
variable "repository_names" { type = list(string) }
variable "environment" {
  type        = string
  description = "The environment name (dev, test, prod)"
}

variable "trusted_accounts" {
  type        = list(string)
  default     = []
  description = "List of AWS Account IDs allowed to pull from this ECR (only used for Dev)"
}