output "vpc_summary" {
  description = "Detailed summary of all resources created by the VPC module"
  value = {
    vpc_id        = module.vpc.vpc_id
    subnets       = module.vpc.subnet_ids
    db_subnet_grp = module.vpc.aws_db_subnet_group_name

    # Security Groups
    security_groups = {
      lambda    = module.vpc.lambda_sg_id
      rds       = module.vpc.rds_sg_id
      endpoints = module.vpc.endpoints_sg
    }

    # VPC Endpoints
    endpoints = {
      s3             = module.vpc.s3_gateway_id
      kms            = module.vpc.kms_id
      secretsmanager = module.vpc.secretmanager_id
    }

    # Monitoring
    cloudwatch_log_arn = module.vpc.cloudwatch_log
  }
}

output "storage_summary" {
  description = "Detailed summary of all storage resources created by the S3 and RDS Module"
  value = {
    bucket_arn  = module.s3.bucket_arn
    bucket_id   = module.s3.bucket_id
    bucket_name = module.s3.bucket_name
  }
}
