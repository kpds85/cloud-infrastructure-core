output "deployment_summary" {
  description = "Final deployment details for the FAIR project"
  value = {
    database = {
      instance_id = module.rds.identifier
      endpoint    = module.rds.rds_address
      port        = 3306
      db_name     = "plantdata" # Matches your RDS resource code
      master_user = "admin"
      # Helper for developers to test connection from a bastion/internal host
      connection_string = "mysql -h ${module.rds.rds_address} -P 3306 -u admin -p"
    }
    security = {
      secret_name = "rds-db-password-dev-v1"
      secret_arn  = module.secrets.secret_arn
      kms_key_arn = module.secrets.kms_key_arn
    }
    compute = {
      lambda_name = module.lambda.lambda_function_name
      lambda_arn  = module.lambda.lambda_function_arn
      # Tells the dev exactly what function to trigger for testing
      test_command = "aws lambda invoke --function-name ${module.lambda.lambda_function_name} out.json"
      api_endpoint = module.api_gateway.api_endpoint
    }
    networking = {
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
}
