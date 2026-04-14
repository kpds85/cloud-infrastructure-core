# -----------------------------------------------------------------------------
# IAM Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Define IAM roles and policies for IoT Role Alias.
#   - Enforce least-privilege access to S3/ECR resources.
#
# Responsibilities:
#   - Create IAM role for IoT Role Alias with scoped bucket/prefix permissions.
#   - Attach policies to roles with strict boundaries.


resource "aws_iam_role" "tes_role" {
  name = "GreengrassTESRole-${var.env}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "://amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "s3_access" {
  name = "S3UploadPolicy-${var.env}"
  role = aws_iam_role.tes_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:PutObject", "s3:AbortMultipartUpload", "s3:ListBucket"]
      Effect   = "Allow"
      Resource = [var.bucket_arn, "${var.bucket_arn}/*"]
    }]
  })
}

