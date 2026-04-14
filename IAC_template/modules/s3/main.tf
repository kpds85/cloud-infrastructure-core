# -----------------------------------------------------------------------------
# S3 Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide secure storage for plant image uploads and AI model artifacts.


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
