
# Managed By : CloudDrove
# Copyright @ CloudDrove. All Right Reserved.

##------------------------------------------------------------------------------
## Provider
##------------------------------------------------------------------------------
provider "aws" {
  region = "ca-central-1"
}

data "aws_caller_identity" "current" {}

##------------------------------------------------------------------------------
## Local
##------------------------------------------------------------------------------
locals {
  name        = "athena"
  environment = "test"
  label_order = ["name", "environment"]
}

##------------------------------------------------------------------------------
## AWS S3
##------------------------------------------------------------------------------
module "s3_bucket" {
  source        = "clouddrove/s3/aws"
  version       = "2.0.2"
  name          = format("%s-bucket-test", local.name)
  versioning    = true
  acl           = "private"
  force_destroy = true
}

##------------------------------------------------------------------------------
## AWS Athena Module
##------------------------------------------------------------------------------

module "athena" {
  source                  = "../../"
  name                    = local.name
  environment             = local.environment
  label_order             = local.label_order
  enabled                 = true
  workgroup_force_destroy = true

  # S3 Bucket Configuration
  create_s3_bucket    = false
  athena_s3_bucket_id = module.s3_bucket.id
  s3_output_path      = "outputs/" # The S3 bucket path used to store query results
  bucket_versioning   = true

  # Database for Athena
  databases = {
    database1 = {
      force_destroy = true
      properties = {
        custom_prop_1 = "example"
      }
      encryption_configuration = {
        encryption_option = "SSE_KMS"
      }
    }
  }

  # Data catalog to test terraform
  data_catalogs = {
    glue1 = {
      description = "This is an example to test Terraform"
      type        = "GLUE"
      parameters = {
        catalog-id = data.aws_caller_identity.current.account_id # The catalog_id is the account ID of the AWS account to which the AWS Glue catalog belongs.
      }
    }
  }

  # Named Queries to test terraform
  named_queries = {
    query1 = {
      database    = "database1"
      description = "This is an example query to test Terraform"
      query       = "SELECT * FROM example_table LIMIT 10;"
    }
  }

  # Prepared statements to test terraform
  prepared_statements = {
    statement1 = {
      description     = "This is an example prepared statement to test Terraform"
      query_statement = "SELECT * FROM database1.example_table WHERE id = ?"
    }
  }
}
