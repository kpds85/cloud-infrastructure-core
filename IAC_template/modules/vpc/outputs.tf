# Expose values from your resources (created in main.tf) to:
# Be displayed after terraform apply (so you can see important IDs/URLs).
# Be consumed by other modules or environments (when you chain modules together).


output "vpc_id" { value = aws_vpc.this.id }
output "subnet_ids" { value = [aws_subnet.private_a.id, aws_subnet.private_b.id] }
output "aws_db_subnet_group_name" { value = aws_db_subnet_group.this.name }

output "s3_gateway_id" { value = aws_vpc_endpoint.s3_gateway.id }
# output "s3_interface_id" { value = aws_vpc_endpoint.s3_interface.id }
output "kms_id" { value = aws_vpc_endpoint.kms.id }
output "secretmanager_id" { value = aws_vpc_endpoint.secretsmanager.id }

output "lambda_sg_id" { value = aws_security_group.lambda_sg.id }
output "rds_sg_id" { value = aws_security_group.rds_sg.id }
output "endpoints_sg" { value = aws_security_group.vpc_endpoints_sg.id }

output "cloudwatch_log" { value = aws_cloudwatch_log_group.vpc_flow[0].arn }




