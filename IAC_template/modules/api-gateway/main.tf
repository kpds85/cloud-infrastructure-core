# -----------------------------------------------------------------------------
# API Gateway Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Creates an AWS API Gateway REST API to expose the Lambda function.
#   - Configures HTTP methods and integrations with Lambda.
#   - Enables API invocation of the backend Lambda function.
#
# Responsibilities:
#   - Create REST API Gateway
#   - Define resource paths and HTTP methods
#   - Integrate with Lambda function
#   - Deploy API to stages
#
# Integration:
#   - Accepts Lambda function ARN and name
#   - Provides API endpoint for client access
#   - Works with Lambda permissions for invocation



# 1. Create the REST API
resource "aws_apigatewayv2_api" "this" {
  name          = "api-gateway-${var.env}"
  protocol_type = "HTTP"

  cors_configuration {
    allow_origins = var.allowed_origins
    allow_methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
    allow_headers = ["*"]
  }
}

# 2. Create a default integration for Lambda
resource "aws_apigatewayv2_integration" "lambda" {
  api_id             = aws_apigatewayv2_api.this.id
  integration_type   = "AWS_PROXY"
  integration_uri    = var.lambda_function_arn
  integration_method = "POST"

}

# 3. Create a default route
resource "aws_apigatewayv2_route" "default" {
  api_id    = aws_apigatewayv2_api.this.id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.lambda.id}"
}

# 4. Create a stage for deployment
resource "aws_apigatewayv2_stage" "this" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true
}

# 4. Lambda Permission for API Gateway Invocation
resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.this.execution_arn}/*/*"
}


