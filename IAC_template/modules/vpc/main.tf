# -----------------------------------------------------------------------------
# VPC Module
# -----------------------------------------------------------------------------
# Purpose:
#   - Provide isolated networking environment for RDS and Lambda.
#
# Responsibilities:
#   - Create VPC, subnets (public/private), route tables.
#   - Configure security groups for S3.
#

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "vpc-${var.env}" }
}

resource "aws_security_group" "s3_endpoint_sg" {
  name   = "s3-endpoint-sg-${var.env}"
  vpc_id = aws_vpc.this.id
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.dsv_on_prem_cidr]
  }
}
