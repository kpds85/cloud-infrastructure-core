# -----------------------------------------------------------------------------
# ECR Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Host AI model containers for deployment to Greengrass devices.
#   - Provide secure, private registry access for plant devices.
#
# Responsibilities:
#   - Create ECR repositories for AI models.
#   - Apply repository policies to restrict access.
#   - Enable image scanning for vulnerabilities.
#   - Define retention policies for old model versions.
#
# Integration:
#   - Backend issues presigned ECR URLs or IAM role credentials.
#   - Greengrass devices pull models directly over Direct Connect.
#   - IoT Core ensures only trusted devices can request model access.