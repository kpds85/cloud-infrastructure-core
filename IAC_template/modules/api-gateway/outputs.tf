# Output values from API Gateway module
output "api_endpoint" {
  value       = aws_apigatewayv2_stage.this.invoke_url
  description = "The API Gateway invoke URL"
}

