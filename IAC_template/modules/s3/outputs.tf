# Expose values from your resources (created in main.tf) to:
# Be displayed after terraform apply (so you can see important IDs/URLs).
# Be consumed by other modules or environments (when you chain modules together).

output "bucket_arn" { value = aws_s3_bucket.this.arn }
output "bucket_id" { value = aws_s3_bucket.this.id }
output "bucket_name" { value = aws_s3_bucket.this.bucket }
