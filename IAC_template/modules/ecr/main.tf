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

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Optional: Add a lifecycle policy to clean up old images (Enterprise Best Practice)
resource "aws_ecr_lifecycle_policy" "cleanup" {
  for_each   = aws_ecr_repository.this
  repository = each.value.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep only last 10 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = { type = "expire" }
    }]
  })
}
