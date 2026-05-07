resource "aws_kms_key" "rds_key" {
  description = "KMS key for RDS"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::099014786457:root" # This allows IAM policies to grant access
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowLambdaAndUserToDecrypt"
        Effect = "Allow"
        Principal = {
          AWS = [
            "arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole", # You (or your deployer)
            var.lambda_iamrole_arn                                          # The Lambda
          ]
        }
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey",
          "kms:CreateGrant"
        ]
        Resource = "*"
      }
    ]
  })
}
# alias info
resource "aws_kms_alias" "rds_key_alias" {
  name          = "alias/rds-secret-key-${var.env}"
  target_key_id = aws_kms_key.rds_key.key_id
}
