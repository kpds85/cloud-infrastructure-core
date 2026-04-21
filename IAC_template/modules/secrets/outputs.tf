output "kms_key_arn" { value = aws_kms_key.rds_key.arn }
output "secret_arn" { value = aws_secretsmanager_secret.db_secret.arn }
output "db_password" { value = random_password.db_password.result } # For RDS initial setup

