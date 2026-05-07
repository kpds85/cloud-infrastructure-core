# -----------------------------------------------------------------------------
# VPC Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide isolated networking environment for RDS and Lambda.
#   - Defines the gateway End point for within VPC and Interface end point for outside world.
#
# Responsibilities:
#   - Create VPC, subnets (public/private), route tables.
#   - Configure security groups for S3.
#

# -----------------------------------------------------------------------------
# 1. VPC & Core Networking (10.0.0.0/23)
# -----------------------------------------------------------------------------
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "vpc-${var.env}" }
}

# -----------------------------------------------------------------------------
# 2. Multi-AZ Private Subnet configurations
# -----------------------------------------------------------------------------
resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.1.0/25"
  availability_zone = "${var.aws_region}a"
  tags              = { Name = "subnet-private-a-${var.env}" }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = "10.0.1.128/25"
  availability_zone = "${var.aws_region}b"
  tags              = { Name = "subnet-private-b-${var.env}" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "rt-private-${var.env}" }
}

resource "aws_route_table_association" "assoc_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "assoc_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

# -----------------------------------------------------------------------------
# 3. VPC Endpoints for s3 , kms , secretsmanager
# -----------------------------------------------------------------------------

# Use Case 1: Gateway Endpoint (Free, for Lambda/ECS)
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}

/*
# Use Case 2: Interface Endpoint (For Plant via Direct Connect), uncomment when we are ready
resource "aws_vpc_endpoint" "s3_interface" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.s3_interface_sg.id]
  subnet_ids          = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  private_dns_enabled = false # Must be false to coexist with Gateway Endpoint
}
*/

resource "aws_vpc_endpoint" "secretsmanager" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.secretsmanager"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  security_group_ids  = [aws_security_group.vpc_endpoints_sg.id]
  private_dns_enabled = true
}

# KMS Interface Endpoint
resource "aws_vpc_endpoint" "kms" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.kms"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  security_group_ids  = [aws_security_group.vpc_endpoints_sg.id]
  private_dns_enabled = true
}


# -----------------------------------------------------------------------------
# 4. Security Groups (Least Privilege) and SG Rules
# -----------------------------------------------------------------------------
/*
# Interface Endpoint SG (Allows plant to hit S3 private IP)
resource "aws_security_group" "s3_interface_sg" {
  name   = "s3-interface-sg-${var.env}"
  vpc_id = aws_vpc.this.id
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.dsv_on_prem_cidr]
  }
}
*/
# The Lambda Function SG
resource "aws_security_group" "lambda_sg" {
  name        = "lambda-sg-${var.env}"
  description = "Security group for API Lambda"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "lambda-sg-${var.env}" }
}

# The RDS Database SG
resource "aws_security_group" "rds_sg" {
  name        = "rds-sg-${var.env}"
  description = "Security group for RDS Database"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "rds-sg-${var.env}" }
}

# The AWS Service Endpoints SG (KMS & Secrets)
resource "aws_security_group" "vpc_endpoints_sg" {
  name        = "vpc-endpoints-sg-${var.env}"
  description = "Security group for VPC Interface Endpoints"
  vpc_id      = aws_vpc.this.id

  tags = { Name = "vpc-endpoints-sg-${var.env}" }
}

# -----------------------------------------------------------------------------
# Rules for Lambda to RDS and Lamda to Endpoints
# -----------------------------------------------------------------------------

# --- LAMBDA -> RDS CONNECTION ---

resource "aws_security_group_rule" "lambda_to_rds_egress" {
  type                     = "egress"
  from_port                = 3306 # Change to 5432 if using Postgres
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.lambda_sg.id
  source_security_group_id = aws_security_group.rds_sg.id
}

resource "aws_security_group_rule" "rds_from_lambda_ingress" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = aws_security_group.rds_sg.id
  source_security_group_id = aws_security_group.lambda_sg.id
}

# --- LAMBDA -> VPC ENDPOINTS (KMS/SECRETS) CONNECTION ---

resource "aws_security_group_rule" "lambda_to_endpoints_egress" {
  type                     = "egress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.lambda_sg.id
  source_security_group_id = aws_security_group.vpc_endpoints_sg.id
}

resource "aws_security_group_rule" "endpoints_from_lambda_ingress" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.vpc_endpoints_sg.id
  source_security_group_id = aws_security_group.lambda_sg.id
}

# --- GENERAL OUTBOUND (For CloudWatch Logs) ---
# Lambda needs this to send its own application logs to CloudWatch
resource "aws_security_group_rule" "lambda_logging_egress" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  security_group_id = aws_security_group.lambda_sg.id
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Required for CloudWatch Logs if no endpoint exists"
}


# -----------------------------------------------------------------------------
# 5. RDS Subnet Group (Required for Multi-AZ RDS)
# -----------------------------------------------------------------------------
resource "aws_db_subnet_group" "this" {
  name       = "db-subnet-group-${var.env}"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  tags       = { Name = "db-subnet-group" }
}

# -----------------------------------------------------------------------------
# 6. Enable Flow Logging in Cloudwatch for debugging
# -----------------------------------------------------------------------------
# 1. Create the Log Group
resource "aws_cloudwatch_log_group" "vpc_flow" {
  count             = var.enable_flow_log ? 1 : 0
  name              = "/aws/vpc-flow-log/${var.env}"
  retention_in_days = var.log_retention_days
}

# 2. Create the Flow Log
resource "aws_flow_log" "main" {
  count           = var.enable_flow_log ? 1 : 0
  iam_role_arn    = aws_iam_role.vpc_flow_log[0].arn
  log_destination = aws_cloudwatch_log_group.vpc_flow[0].arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.this.id
}
