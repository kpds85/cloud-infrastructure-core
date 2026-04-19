# Expose values from your resources (created in main.tf) to:
# Be displayed after terraform apply (so you can see important IDs/URLs).
# Be consumed by other modules or environments (when you chain modules together).


output "vpc_id" { value = aws_vpc.this.id }
output "s3_gateway_id" { value = aws_vpc_endpoint.s3_gateway.id }
output "s3_interface_id" { value = aws_vpc_endpoint.s3_interface.id }


