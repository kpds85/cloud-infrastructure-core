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
    awscc = {
      source  = "hashicorp/awscc"
      version = "~> 1.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

# 2. THE PROVIDER BLOCK (The actual connection)

provider "aws" {

  region = var.region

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
  # Modify the execution role account ID in variable to official Dev/test/prod once account setup is ready.
  # Once using GitLabRole in tooling account it logs in and Gitlabrole is trusted by FAIRIACTerraformExecutionRole living in dev/test/prod, 
  # Thus Terraform code will be assuming execution role of dev/test/prod Account from Tooling account to create VPC,Secrets, RDS, S3, Lambda.
  # ==========================================================
  assume_role {
    role_arn     = var.target_execution_role_arn
    session_name = "GitLab-${var.env_name}-Deployment"
  }
}

provider "awscc" {
  region = var.region

  assume_role = {
    role_arn     = var.target_execution_role_arn
    session_name = "GitLab-AWSCC-${var.env_name}-Deployment"
  }
}

# 4. THE LOCAL PROVIDER BLOCK (Must remain empty)
provider "local" {
  # Leave empty. Arguments like 'region' do not exist here.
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
  source             = "./modules/vpc"
  vpc_cidr           = var.vpc_cidr
  dsv_on_prem_cidr   = var.dsv_on_prem_cidr
  env                = var.env_name
  aws_region         = var.region
  enable_flow_log    = var.enable_flow_log
  log_retention_days = var.log_retention
}

module "s3" {
  source        = "./modules/s3"
  s3_gateway_id = module.vpc.s3_gateway_id
  # uncomment s3_interface_id when we support plant direct uploads
  # s3_interface_id = module.vpc.s3_interface_id
  bucket_name = var.bucket_name
  env         = var.env_name
}

module "secrets" {
  source             = "./modules/secrets"
  env                = var.env_name
  db_address         = module.rds.rds_address
  lambda_iamrole_arn = module.lambda.lambda_iamrole_arn
}

module "rds" {
  source               = "./modules/rds"
  db_subnet_group_name = module.vpc.aws_db_subnet_group_name
  rds_sg_id            = module.vpc.rds_sg_id
  env                  = var.env_name
  db_password          = module.secrets.db_password
  kms_key_arn          = module.secrets.kms_key_arn
}

# Comment out all code below

module "ecr" {
  source           = "./modules/ecr"
  repository_names = var.repository_names
  environment      = var.env_name
  trusted_accounts = var.trusted_accounts
}

module "lambda" {
  source     = "./modules/lambda"
  depends_on = [module.ecr]
  env        = var.env_name

  # Network - Essential for connecting to RDS and S3 Gateway
  private_subnet_ids = module.vpc.subnet_ids
  lambda_sg_id       = module.vpc.lambda_sg_id

  # Storage access
  s3_bucket_arn  = module.s3.bucket_arn
  s3_bucket_name = module.s3.bucket_name

  # Security & Database (Approach B)
  # Pass the ARNs so the Lambda IAM Role can be granted access
  secret_arn  = module.secrets.secret_arn
  kms_key_arn = module.secrets.kms_key_arn
  rds_address = module.rds.rds_address

  # Image Source
  lambda_repo_url         = module.ecr.repository_urls["lambda-api-1"]
  lambda_service_versions = var.lambda_service_versions
}

## Deploy API Gateway AFTER Lambda (uses Lambda outputs)
module "api_gateway" {
  source               = "./modules/api-gateway"
  env                  = var.env_name
  lambda_function_arn  = module.lambda.lambda_function_arn  # ← From Lambda
  lambda_function_name = module.lambda.lambda_function_name # ← From Lambda
  allowed_origins      = ["*"]
}

module "iot_core" {
  source      = "./modules/iot"
  environment = var.env_name
}

module "greengrass_core" {
  source          = "./modules/green-grass"
  environment     = var.env_name
  thing_group_arn = module.iot_core.thing_group_arn
  tes_role_name   = module.iot_core.tes_role_name
  app_versions    = var.onprem_service_versions
}




