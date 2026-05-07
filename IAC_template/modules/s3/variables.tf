#These are inputs defined by the module author. 
#They describe what can be customized when someone uses the module.

variable "bucket_name" { type = string }
variable "env" { type = string }
variable "s3_gateway_id" { type = string }
# uncomment when plant upload is ready
# variable "s3_interface_id" { type = string }