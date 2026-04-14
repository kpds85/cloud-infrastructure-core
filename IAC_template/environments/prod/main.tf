# -----------------------------------------------------------------------------
# Production Environment - Infrastructure as Code
# -----------------------------------------------------------------------------
# Purpose:
#   - Host the live backend API serving client applications.
#
# Responsibilities:
#   - Deploy all modules (VPC, RDS, Secrets, Lambda, API Gateway) with production-grade sizing.
#   - Enforce strict security and compliance (least-privilege IAM, private subnets).
#   - Ensure JWT authentication via Azure AD is mandatory for all client calls.
#
# Integration:
#   - RDS stores live car damage info.
#   - Secrets Manager holds production DB credentials with rotation enabled.
#   - Lambda runs production backend app code.
#   - API Gateway exposes endpoints with JWT authorizer (Azure AD).
#
# Notes:
#   - Changes require approval before CI/CD applies to prod branch.
#   - Monitoring and logging integrated (CloudWatch, alarms).
#   - Teardown is not expected; this is the persistent environment.