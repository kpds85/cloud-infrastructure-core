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



# Standard VPC


# Subnet for Lambda/ECS
resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.this.id
  cidr_block = "10.0.1.0/24"
  tags       = { Name = "private-subnet" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
}

resource "aws_route_table_association" "private_assoc" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# USE CASE 2: Gateway Endpoint (Free, Internal VPC traffic)
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}

# USE CASE 1 PREP: Interface Endpoint (For Plant via Direct Connect)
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

resource "aws_vpc_endpoint" "s3_interface" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.s3_interface_sg.id]
  subnet_ids          = [aws_subnet.private.id]
  private_dns_enabled = false # Must be false for S3 to coexist with Gateway
}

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
# 2. Multi-AZ Private Subnets (For RDS, Lambda, and Endpoints)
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
# 3. VPC Endpoints for S3 (Combined Strategy)
# -----------------------------------------------------------------------------

# Use Case 2: Gateway Endpoint (Free, for Lambda/ECS)
resource "aws_vpc_endpoint" "s3_gateway" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
}

# Use Case 1: Interface Endpoint (For Plant via Direct Connect)
resource "aws_vpc_endpoint" "s3_interface" {
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.s3_interface_sg.id]
  subnet_ids          = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  private_dns_enabled = false # Must be false to coexist with Gateway Endpoint
}

# -----------------------------------------------------------------------------
# 4. Security Groups (Least Privilege)
# -----------------------------------------------------------------------------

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

# Cloud API Lambda SG (The source of DB queries)
resource "aws_security_group" "lambda_sg" {
  name   = "lambda-sg-${var.env}"
  vpc_id = aws_vpc.this.id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# RDS SG (Locked down to only accept the Lambda)
resource "aws_security_group" "rds_sg" {
  name   = "rds-sg-${var.env}"
  vpc_id = aws_vpc.this.id
  ingress {
    from_port       = 3306 # Change to 5432 for Postgres
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.lambda_sg.id] # SG Nesting
    description     = "Access allowed only from the API Lambda"
  }
}

# -----------------------------------------------------------------------------
# 5. RDS Subnet Group (Required for Multi-AZ RDS)
# -----------------------------------------------------------------------------
resource "aws_db_subnet_group" "this" {
  name       = "db-subnet-group-${var.env}"
  subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  tags       = { Name = "db-subnet-group" }
}

