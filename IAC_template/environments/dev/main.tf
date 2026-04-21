# -----------------------------------------------------------------------------
# Dev Environment - Infrastructure as Code
# -----------------------------------------------------------------------------
# Purpose:
#   - Calls each module with dev specific variable values to provision the resources specified in modules.
#
# Responsibilities:
#   - Instantiate core modules (VPC, RDS, Secrets, Lambda, API Gateway).
#   - Use smaller instance sizes and minimal cost configurations.
#
# Notes:
#   - This environment is non-production, teardown is expected after demos/tests.
#   - CI/CD pipeline automatically applies changes on dev branch without approval.


# 1. THE TERRAFORM BLOCK
terraform {
  required_version = ">= 1.2"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend settings go here too
  backend "s3" {
    # (Values usually passed via backend.tfvars during init)
  }
}

# 2. THE PROVIDER BLOCK (The actual connection)

provider "aws" {

  region = "us-east-1"

  default_tags {
    tags = {
      Environment = var.env_name
      Project     = "FAIR_${var.env_name}"
      Owner       = "Ferrari-NBD-Department"
      ManagedBy   = "Terraform"
    }
  }
  # ==========================================================
  # PHASE 2: CROSS-ACCOUNT "HOP"
  # Uncomment this block when your Tooling/Dev account setup is ready.
  # ==========================================================
  # assume_role {
  #   role_arn     = var.target_execution_role_arn
  #   session_name = "GitLab-${var.env}-Deployment"
  # }
}

resource "aws_resourcegroups_group" "poc_group" {
  name = "FAIR_${var.env_name}_group"

  resource_query {
    query = <<JSON
{
  "ResourceTypeFilters": ["AWS::AllSupported"],
  "TagFilters": [
    {
      "Key": "Project",
      "Values": ["FAIR_${var.env_name}"]
    }
  ]
}
JSON
  }
}

module "vpc" {
  source           = "../../modules/vpc"
  vpc_cidr         = var.vpc_cidr
  dsv_on_prem_cidr = var.dsv_on_prem_cidr
  env              = var.env_name
  aws_region       = var.region
}

module "s3" {
  source          = "../../modules/s3"
  s3_gateway_id   = module.vpc.s3_gateway_id
  s3_interface_id = module.vpc.s3_interface_id
  bucket_name     = var.bucket_name
  env             = var.env_name
}

module "rds" {
  source               = "../../modules/rds"
  db_subnet_group_name = module.vpc.aws_db_subnet_group_name
  rds_sg_id            = module.vpc.rds_sg_id
  env                  = var.env_name
  db_password          = var.db_password
}

module "ecr" {
  source           = "../../modules/ecr"
  repository_names = var.repository_names
}

module "lambda" {
  source             = "../../modules/lambda"
  env                = var.env_name
  s3_bucket_arn      = module.s3.bucket_arn
  private_subnet_ids = module.vpc.subnet_ids
  lambda_sg_id       = module.vpc.lambda_sg_id
  s3_bucket_name     = module.s3.bucket_name
  rds_address        = module.rds.rds_address
  lambda_repo_url    = module.ecr.repository_urls["lambda-api-1"]
}

# Deploy API Gateway AFTER Lambda (uses Lambda outputs)
module "api_gateway" {
  source               = "../../modules/api-gateway"
  env                  = var.env_name
  lambda_function_arn  = module.lambda.lambda_function_arn  # ← From Lambda
  lambda_function_name = module.lambda.lambda_function_name # ← From Lambda
  allowed_origins      = ["*"]
}

#module "iam" {
#  source     = "../../modules/iam"
#  bucket_arn = module.s3.bucket_arn
#  env        = var.env_name
#}

# AWS IoT module configuration
# - Creates IoT things, certificates, and policies for device connectivity
# - Uses environment-specific naming to isolate resources per environment

# module "iot" {
#    source     = "../../modules/iot"
#    thing_name = "PlantDevice_${var.env_name}"  # Unique device identifier per environment
#    region     = var.region                      # AWS region for IoT resources
#    env        = var.env_name                    # Environment tag for resource organization
#    role_arn   = module.iam.role_arn             # IAM role for IoT service permissions
#}
