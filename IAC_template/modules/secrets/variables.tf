#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.
variable "env" { type = string }
variable "db_address" { type = string }
variable "lambda_iamrole_arn" { type = string }