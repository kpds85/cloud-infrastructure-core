# -----------------------------------------------------------------------------
# S3 Module
# -----------------------------------------------------------------------------

resource "aws_s3_bucket" "this" {
  bucket = "${var.bucket_name}-${var.env}"
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# AllowAccess From Specific VPCEndpoints Only
resource "aws_s3_bucket_policy" "allow_vpc_only" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowAccessFromSpecificVPCEndpointOnly"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
        Condition = {
          StringEquals = {
            "aws:sourceVpce" = [var.s3_gateway_id]
          }
        }
      }
    ]
  })
}
