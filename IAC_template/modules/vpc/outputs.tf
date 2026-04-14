# Expose values from your resources (created in main.tf) to:
# Be displayed after terraform apply (so you can see important IDs/URLs).
# Be consumed by other modules or environments (when you chain modules together).


output "vpc_id" { value = aws_vpc.this.id }
output "s3_sg_id" { value = aws_security_group.s3_endpoint_sg.id }
