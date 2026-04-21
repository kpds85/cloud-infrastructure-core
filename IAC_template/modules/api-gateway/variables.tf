# Input variables for API Gateway module
variable "env" {
  type        = string
  description = "Environment name (dev, test, prod)"
}

variable "lambda_function_arn" {
  type        = string
  description = "ARN of the Lambda function to integrate with API Gateway"
}

variable "lambda_function_name" {
  type        = string
  description = "Name of the Lambda function for permissions"
}

variable "allowed_origins" {
  type        = list(string)
  description = "Allowed origins for CORS"
  default     = ["*"]
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention in days"
  default     = 7
}
