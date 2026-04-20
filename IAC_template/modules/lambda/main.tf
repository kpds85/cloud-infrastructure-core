# -----------------------------------------------------------------------------
# Lambda Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Deploys backend application code as an AWS Lambda function.
#   - Acts as the API backend to process car position info and query damage data.
#
# Responsibilities:
#   - Package and deploy Lambda (Docker image or zip).
#   - Configure environment variables (DB secret ARN, DB name).
#   - Attach IAM role with least-privilege access (Secrets Manager + VPC).
#
# Integration:
#   - Reads DB credentials from Secrets Manager.
#   - Connects to RDS via VPC security group.
#   - Invoked by API Gateway routes.

# 1. IAM Role for Lambda
resource "aws_iam_role" "this" {
  name = "lambda-exec-role-${var.env}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "://amazonaws.com" }
    }]
  })
}

# 2. Attach Managed Policy for VPC Networking 
# This provides the ec2:CreateNetworkInterface permissions you asked about
resource "aws_iam_role_policy_attachment" "vpc_access" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# 3. Custom Policy for S3 Access
resource "aws_iam_role_policy" "s3_access" {
  name = "lambda-s3-access-${var.env}"
  role = aws_iam_role.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
      Effect = "Allow"
      Resource = [
        var.s3_bucket_arn,
        "${var.s3_bucket_arn}/*"
      ]
    }]
  })
}

# This automatically zips your index.py every time you run terraform plan/apply
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/index.py"
  output_path = "${path.module}/lambda_function.zip"
}

# 4. The Lambda Function
resource "aws_lambda_function" "this" {
  function_name = "api-handler-${var.env}"
  role          = aws_iam_role.this.arn
  handler       = "index.handler"
  runtime       = "python3.9"

  # Uses the ZIP created by the archive_file data block
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [var.lambda_sg_id]
  }

  # These variables are injected into your Python 'os.environ'
  environment {
    variables = {
      DB_HOST = var.rds_address
      BUCKET  = var.s3_bucket_name
    }
  }
}