#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.
variable "env" { type = string }
variable "s3_bucket_arn" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "lambda_sg_id" { type = string }
variable "s3_bucket_name" { type = string }
variable "lambda_repo_url" { type = string }
variable "kms_key_arn" {}
variable "secret_arn" { type = string }
variable "rds_address" {}

