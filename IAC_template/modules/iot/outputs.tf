# Expose values from your resources (created in main.tf) to:
# Be displayed after terraform apply (so you can see important IDs/URLs).
# Be consumed by other modules or environments (when you chain modules together).

output "thing_arn" {
  value       = aws_iot_thing.this.arn
  description = "The ARN of the registered IoT Thing"
}

output "role_alias" {
  value       = aws_iot_role_alias.this.alias
  description = "The name of the IoT Role Alias created for S3 access"
}

output "iot_endpoint" {
  value       = data.aws_iot_endpoint.data_ats.endpoint_address
  description = "The primary IoT Data-ATS endpoint for the device to connect to"
}

output "credential_endpoint" {
  value       = data.aws_iot_endpoint.credential_provider.endpoint_address
  description = "The endpoint used by the Greengrass Token Exchange Service"
}

# Sensitive outputs for manual handover to the engineer
output "certificate_pem" {
  value     = aws_iot_certificate.this.certificate_pem
  sensitive = true
}

output "private_key" {
  value     = aws_iot_certificate.this.private_key
  sensitive = true
}

