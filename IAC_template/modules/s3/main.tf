# -----------------------------------------------------------------------------
# S3 Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide secure storage for plant image uploads and AI model artifacts.
    - Define endpoints only policy to access the S3.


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

# The "Lock" Policy, access only via end points
resource "aws_s3_bucket_policy" "restrict_to_endpoints" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AccessFromSpecificEndpointsOnly"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.this.arn,
          "${aws_s3_bucket.this.arn}/*"
        ]
        Condition = {
          StringEquals = {
            # Allows both the Free Gateway (Lambda) and the Private Interface (Plant)
            "aws:sourceVpce" = [
              aws_vpc_endpoint.s3_gateway.id,
              aws_vpc_endpoint.s3_interface.id
            ]
          }
        }
      }
    ]
  })
}
