# 1. Final Destination Data Bucket for Stream Manager
resource "aws_s3_bucket" "data_bucket" {
  bucket        = "my-onprem-data-stream-${var.environment}"
  force_destroy = var.environment == "dev" ? true : false
}

# 2. Shared Greengrass Artifacts Registry Bucket
resource "aws_s3_bucket" "gg_artifacts" {
  bucket        = "my-greengrass-central-artifacts-${var.environment}"
  force_destroy = var.environment == "dev" ? true : false
}

# 3. FUTURE-PROOFING: ECR Registry for Container Transitions
# resource "aws_ecr_repository" "edge_app_repo" {
# name                 = "edge-folder-scanner-service"
# image_tag_mutability = "IMMUTABLE"
#}

# 4. Permissions Policy: S3 (Zip) Read/Write + ECR (Container) Image Pulls
resource "aws_iam_role_policy" "edge_permissions" {
  name = "${var.environment}-EdgeExecutionPermissionsPolicy"
  role = var.tes_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"]
        Resource = [
          aws_s3_bucket.data_bucket.arn,
          "${aws_s3_bucket.data_bucket.arn}/*",
          "${aws_s3_bucket.gg_artifacts.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]
        Resource = "*"
      }
    ]
  })
}

# 5. Core Environment Fleet Deployment Model
resource "awscc_greengrassv2_deployment" "fleet_deployment" {
  target_arn      = var.thing_group_arn
  deployment_name = "${var.environment}-fleet-deployment"

  components = {
    "aws.greengrass.TokenExchangeService" = { component_version = "2.0.10" }
    "aws.greengrass.StreamManager"        = { component_version = "2.1.9" }

    # Custom Application Component driven dynamically by App Pipeline outputs
    "com.fair.imageuploader" = {
      component_version = var.app_versions["com.fair.imageuploader"]

      # FIX: Pass as a native HCL object map rather than stringifying the whole block
      configuration_update = {
        merge = jsonencode({
          Environment  = var.environment
          TargetBucket = aws_s3_bucket.data_bucket.id
        })
      }
    }
  }
}
