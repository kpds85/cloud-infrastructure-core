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
resource "aws_ecr_repository" "edge_app_repo" {
  name                 = "fair-edge-folder-scanner-service"
  image_tag_mutability = "IMMUTABLE"
}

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

    "aws.greengrass.Nucleus" = {
      component_version = "2.17.0"
    }

    # 2. KEPT AT YOUR WORKING VERSION: Handles local IAM credentials mapping safely
    "aws.greengrass.TokenExchangeService" = {
      component_version = "2.0.3"
    }

    # 3. Binds the streaming network globally for the Docker bridge namespace
    "aws.greengrass.StreamManager" = {
      component_version = "2.3.0"
      configuration_update = {
        merge = jsonencode({
          STREAM_MANAGER_STORE_ROOT_DIR = "/greengrass/v2/work/aws.greengrass.StreamManager"
          serverUri                     = "0.0.0.0"
          exportDefinition = {
            s3 = {
              enabled = true
            }
          }
        })
      }
    }

    # Docker Application Manager 
    "aws.greengrass.DockerApplicationManager" = {
      component_version = "2.0.16"
    }

    # 5. Custom Application Component driven dynamically by App Pipeline outputs
    "com.fair.imageuploader" = {
      component_version = var.app_versions["com.fair.imageuploader"]
      configuration_update = {
        merge = jsonencode({
          Environment  = var.environment
          TargetBucket = aws_s3_bucket.data_bucket.id
        })
      }
    }
  }
}


