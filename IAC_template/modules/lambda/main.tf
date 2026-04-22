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
  handler       = "app.handler"
  package_type  = "Image"

  # Below code to be deleted
  # Uses the ZIP created by the archive_file data block, PRODUCTION 
  # CHANGE: Point to your ECR Image URI instead of 'filename' later like  
  # filename         = data.archive_file.lambda_zip.output_path
  # source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  image_uri = "${var.lambda_repo_url}:latest"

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

