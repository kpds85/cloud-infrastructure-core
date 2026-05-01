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

# Restrict access ONLY to the Gateway Endpoint
resource "aws_s3_bucket_policy" "restrict_to_endpoints" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyAccessExceptViaVPCE"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
        Condition = {
          StringNotEquals = {
            # add var.s3_interface_id when we support plant direct uploads
            "aws:sourceVpce" = [var.s3_gateway_id]
          }
          # if asking person is not the Terraform Role it will be denied. 
          ArnNotLike = {
            "aws:PrincipalArn" = ["arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole"]
          }
        }
      },
      {
        Sid       = "AllowVPCInternalAccess"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
        Condition = {
          StringEquals = {
            # add var.s3_interface_id when we support plant direct uploads
            "aws:sourceVpce" = [var.s3_gateway_id]
          }
        }
      }
    ]
  })
}
