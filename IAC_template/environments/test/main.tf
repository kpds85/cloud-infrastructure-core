# -----------------------------------------------------------------------------
# Test Environment - Infrastructure as Code
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide a controlled environment for integration testing and QA validation.
#
# Responsibilities:
#   - Deploy same modules as dev (VPC, RDS, Secrets, Lambda, API Gateway).
#   - Use medium-sized instances to simulate production load.
#   - Validate JWT authentication and API Gateway routing under test conditions.
#
# Integration:
#   - RDS seeded with test data for damage info.
#   - Secrets Manager stores test DB credentials.
#   - Lambda executes backend app with test configuration.
#   - API Gateway enforces JWT authentication via Azure AD.
#
# Notes:
#   - Used by QA teams for regression and performance testing.
#   - CI/CD pipeline applies changes from test branch after approvals.