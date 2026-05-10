# The Lambda Function
resource "aws_lambda_function" "this" {
  function_name = "api-handler-${var.env}"
  role          = aws_iam_role.this.arn
  package_type  = "Image"

  image_uri = "${var.lambda_repo_url}:${var.lambda_service_versions["lambda-api-1"]}"

  lifecycle {
    ignore_changes = [image_uri]
  }

  vpc_config {
    subnet_ids         = var.private_subnet_ids
    security_group_ids = [var.lambda_sg_id]
  }

  # These variables are injected into your Python 'os.environ'
  environment {
    variables = {
      SECRET_ARN      = var.secret_arn     # From Secrets Module
      DB_HOST         = var.rds_address    # From RDS Module
      S3_BUCKET_NAME  = var.s3_bucket_name # From Storage Module
      FAIR_AWS_REGION = "us-east-1"
      DB_NAME         = "plantdata"
    }
  }
}

# Missing Logging , Cold Start Provisioning (warm lambdas) 
