# Key to Open the Vault created via KMS
resource "aws_kms_key" "rds_key" {
  description             = "KMS key for RDS password encryption"
  deletion_window_in_days = 7
}
# alias info
resource "aws_kms_alias" "rds_key_alias" {
  name          = "alias/rds-secret-key"
  target_key_id = aws_kms_key.rds_key.key_id
}
