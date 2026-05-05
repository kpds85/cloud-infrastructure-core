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



# 4. The Lambda Function
resource "aws_lambda_function" "this" {
  function_name = "api-handler-${var.env}"
  role          = aws_iam_role.this.arn
  package_type  = "Image"

  image_uri = "${var.lambda_repo_url}:a6e8fc13"

  image_config {
    command = ["app.handler"] # Format: "filename.function_name"
  }

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [var.lambda_sg_id]
  }

  # These variables are injected into your Python 'os.environ'
  environment {
    variables = {
      BUCKET     = var.s3_bucket_name
      AWS_REGION = var.env
      
    }
  }
}

