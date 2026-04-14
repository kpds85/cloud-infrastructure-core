#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.

variable "thing_name" {
  type        = string
  description = "The base name for the IoT Thing (e.g., LocalPlantDevice)"
}

variable "env" {
  type        = string
  description = "The environment name (dev, test, prod) used for resource tagging and isolation"
}

variable "role_arn" {
  type        = string
  description = "The ARN of the IAM role that the device will assume via the Role Alias"
}

variable "region" {
  type        = string
  description = "The AWS region where Greengrass is being deployed"
}

