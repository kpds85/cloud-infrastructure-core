
# 3. Create the IAM Role for Flow Logs
resource "aws_iam_role" "vpc_flow_log" {
  count = var.enable_flow_log ? 1 : 0
  name  = "vpc-flow-log-role-${var.env}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
    }]
  })
}

# 4. Attach policy to the Role
resource "aws_iam_role_policy" "vpc_flow_log" {
  count = var.enable_flow_log ? 1 : 0
  role  = aws_iam_role.vpc_flow_log[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Effect   = "Allow"
      Resource = "*"
    }]
  })
}