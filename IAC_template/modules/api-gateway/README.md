# API Gateway Module

## Purpose
This module creates an AWS API Gateway (HTTP API) to expose the backend Lambda function. It provides:
- REST API endpoint for client access
- Integration with the Lambda function
- CORS configuration for web applications
- CloudWatch logging for API calls
- Automatic deployment to stages

## Resources Created
- `aws_apigatewayv2_api` - HTTP API Gateway
- `aws_apigatewayv2_integration` - Lambda integration
- `aws_apigatewayv2_route` - Default route handling
- `aws_apigatewayv2_stage` - API stage for deployment
- `aws_cloudwatch_log_group` - API access logs

## Inputs
| Name | Type | Required | Description |
|------|------|----------|-------------|
| `env` | string | Yes | Environment name (dev, test, prod) |
| `lambda_function_arn` | string | Yes | ARN of the Lambda function to integrate |
| `lambda_function_name` | string | Yes | Name of the Lambda function |
| `allowed_origins` | list(string) | No | Allowed origins for CORS (default: `["*"]`) |
| `log_retention_days` | number | No | CloudWatch log retention days (default: 7) |

## Outputs
| Name | Description |
|------|-------------|
| `api_endpoint` | The API Gateway invoke URL |
| `api_id` | The API Gateway API ID |
| `stage_name` | The API Gateway stage name |

## Usage Example
```hcl
module "api_gateway" {
  source = "./modules/api-gateway"

  env                   = var.env
  lambda_function_arn   = module.lambda.lambda_function_arn
  lambda_function_name  = module.lambda.lambda_function_name
  allowed_origins       = ["https://example.com", "https://app.example.com"]
  log_retention_days    = 30
}
```

## Prerequisites
- Lambda module must be deployed first
- The Lambda function must have the API Gateway invocation permission

## Notes
- The Lambda permission allowing API Gateway to invoke is configured in the Lambda module
- All requests to the API will route to the Lambda function via the default route
- CORS headers are automatically included in responses
