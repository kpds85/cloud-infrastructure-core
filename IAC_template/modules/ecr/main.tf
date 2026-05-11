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

resource "aws_ecr_repository" "this" {
  for_each             = toset(var.repository_names)
  name                 = each.value # The name from the list
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  image_scanning_configuration {
    scan_on_push = true
  }
  # BOOTSTRAP: Pushes a dummy image so Lambda can be created for the first time
  provisioner "local-exec" {
    command = <<EOT
      # 1. Assume the privileged role and export temporary credentials
      export $(printf "AWS_ACCESS_KEY_ID=%s AWS_SECRET_ACCESS_KEY=%s AWS_SESSION_TOKEN=%s" \
      $(aws sts assume-role \
        --role-arn "arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole" \
        --role-session-name "ECR-Bootstrap-Session" \
        --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken]' \
        --output text)) && \
      
      # 2. Perform the Docker login, pull, tag, and push using the assumed identity
      aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin ${self.repository_url} && \
      docker pull public.ecr.aws/lambda/python:3.9 && \
      docker tag public.ecr.aws/lambda/python:3.9 ${self.repository_url}:v0.0.1 && \
      docker push ${self.repository_url}:v0.0.1
    EOT
  }
}

# Optional: Add a lifecycle policy to clean up old images (Enterprise Best Practice)
resource "aws_ecr_lifecycle_policy" "cleanup" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images after 1 day"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 1
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep only last 10 tagged images"
        selection = {
          tagStatus     = "tagged"
          tagPrefixList = ["v"] # Optional: target specific release tags
          countType     = "imageCountMoreThan"
          countNumber   = 10
        }
        action = { type = "expire" }
      }
    ]
  })
}


resource "aws_ecr_repository_policy" "dev_cross_account_access" {
  # This tells Terraform: 
  # If env is dev, loop through the repos. If not, the map is empty {} and nothing is created.
  for_each = var.environment == "tobe_filled_when_test_prod_account_is_ready" ? aws_ecr_repository.this : {}

  repository = each.value.name

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Sid    = "AllowTestAndProdToPullFromDev",
      Effect = "Allow",
      Principal = {
        # Using the same list of accounts you defined in variables
        AWS = [for acc in var.trusted_accounts : "arn:aws:iam::${acc}:root"]
      },
      Action = [
        "ecr:BatchGetImage",
        "ecr:GetDownloadUrlForLayer"
      ]
    }]
  })
}
