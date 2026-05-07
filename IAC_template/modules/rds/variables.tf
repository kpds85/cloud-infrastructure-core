#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.
variable "rds_sg_id" { type = string }
variable "db_subnet_group_name" { type = string }
variable "env" { type = string }
variable "db_password" {}
variable "kms_key_arn" {}


