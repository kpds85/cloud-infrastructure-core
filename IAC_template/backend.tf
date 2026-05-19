terraform {
  required_version = ">= 1.2"

  backend "s3" {
    bucket               = "fair-nbd-terraform-state"
    key                  = "terraform.tfstate"
    region               = "us-east-1"
    workspace_key_prefix = "environments"
    encrypt              = true
    #dynamodb_table       = "fair-terraform-locks"
    use_lockfile = true

    assume_role = {
      role_arn = "arn:aws:iam::099014786457:role/FAIRIACTerraformExecutionRole"
    }
  }


}