# 1. Unified Environment Thing Group (e.g., dev-edge-fleet)
resource "aws_iot_thing_group" "fleet" {
  name = "${var.environment}-edge-fleet"
}

resource "aws_iam_role" "tes_role" {
  name = "${var.environment}-GreengrassTESExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "credentials.iot.amazonaws.com" } # <-- Fixed here
    }]
  })
}

# 3. Attach standard TES trust alias permissions
resource "aws_iot_role_alias" "tes_alias" {
  alias    = "${var.environment}-GreengrassTESRoleAlias"
  role_arn = aws_iam_role.tes_role.arn
}