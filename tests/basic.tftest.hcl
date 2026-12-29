# The AWS provider is mocked, so these tests need no credentials and create nothing.
mock_provider "aws" {
  mock_resource "aws_kms_key" {
    defaults = {
      arn = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
    }
  }
}

variables {
  enabled     = true
  name        = "athena"
  environment = "test"
  label_order = ["name", "environment"]
}

run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled   = false
    databases = { database1 = {} }
  }

  assert {
    condition     = length(aws_athena_workgroup.default) == 0 && length(aws_athena_database.default) == 0
    error_message = "No Athena resources should be created when the module is disabled."
  }
}

run "defaults" {
  command = apply

  variables {
    bucket_name    = "results"
    s3_output_path = "out/"
  }

  assert {
    condition     = aws_athena_workgroup.default[0].name == "athena-test"
    error_message = "Workgroup name should follow label_order."
  }

  assert {
    condition     = aws_athena_workgroup.default[0].configuration[0].result_configuration[0].encryption_configuration[0].kms_key_arn == "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
    error_message = "Workgroup should use the KMS key created by the module."
  }
}

run "existing_bucket_and_keys" {
  command = plan

  variables {
    create_s3_bucket         = false
    athena_s3_bucket_id      = "existing-bucket"
    create_workgroup_kms_key = false
    athena_kms_key           = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
    create_database_kms_key  = false
    databases = {
      database1 = {
        encryption_configuration = {
          encryption_option = "SSE_KMS"
          kms_key           = "arn:aws:kms:us-east-1:123456789012:key/33333333-3333-3333-3333-333333333333"
        }
      }
    }
  }

  assert {
    condition     = output.bucket_id == "existing-bucket" && output.kms_key_arn == var.athena_kms_key
    error_message = "Outputs should report the existing bucket and key."
  }

  assert {
    condition     = aws_athena_workgroup.default[0].configuration[0].result_configuration[0].output_location == "s3://existing-bucket/"
    error_message = "Query results should go to the existing bucket."
  }

  assert {
    condition     = aws_athena_database.default["database1"].encryption_configuration[0].kms_key == var.databases["database1"].encryption_configuration.kms_key
    error_message = "The database should use the supplied KMS key."
  }
}

run "database_key_disabled" {
  command = plan

  variables {
    kms_key_enabled = false
  }

  assert {
    condition     = output.database_kms_key_arn == null
    error_message = "No database KMS key should be created."
  }
}

run "missing_bucket_is_rejected" {
  command = plan

  variables {
    create_s3_bucket = false
  }

  expect_failures = [aws_athena_workgroup.default]
}

run "databases_queries_and_reservations" {
  command = plan

  variables {
    databases = {
      database1 = { comment = "first" }
      database2 = { properties = { owner = "data" }, workgroup = "athena-test", force_destroy = true }
    }
    data_catalogs = {
      glue1 = { description = "Glue", type = "GLUE", parameters = { catalog-id = "123456789012" } }
    }
    named_queries = {
      managed  = { database = "database1", query = "SELECT 1" }
      external = { database = "existing_db", query = "SELECT 1", description = "External database" }
    }
    prepared_statements   = { statement1 = { query_statement = "SELECT ?" } }
    capacity_reservations = { etl = { target_dpus = 24 } }
  }

  assert {
    condition     = aws_athena_named_query.default["managed"].database == "database1" && aws_athena_named_query.default["external"].database == "existing_db"
    error_message = "Named queries should support managed and existing databases."
  }

  assert {
    condition     = aws_athena_prepared_statement.default["statement1"].workgroup == "athena-test" && aws_athena_capacity_reservation.default["etl"].name == "athena-etl"
    error_message = "Unexpected prepared statement or capacity reservation."
  }
}

run "sse_s3_has_no_kms_key" {
  command = plan

  variables {
    workgroup_encryption_option = "SSE_S3"
  }

  assert {
    condition     = aws_athena_workgroup.default[0].configuration[0].result_configuration[0].encryption_configuration[0].kms_key_arn == null
    error_message = "SSE_S3 should not be combined with a KMS key."
  }
}

run "managed_query_results" {
  command = plan

  variables {
    create_s3_bucket                    = false
    managed_query_results_configuration = { kms_key = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222" }
  }

  assert {
    condition     = length(aws_athena_workgroup.default[0].configuration[0].result_configuration) == 0 && aws_athena_workgroup.default[0].configuration[0].managed_query_results_configuration[0].enabled
    error_message = "Managed query results should replace the S3 result configuration."
  }
}

run "all_workgroup_options" {
  command = plan

  variables {
    workgroup_description                        = "Analytics"
    workgroup_state                              = "DISABLED"
    workgroup_expected_bucket_owner              = "123456789012"
    workgroup_s3_acl_option                      = "BUCKET_OWNER_FULL_CONTROL"
    enable_minimum_encryption_configuration      = true
    requester_pays_enabled                       = true
    selected_engine_version                      = "Athena engine version 3"
    execution_role                               = "arn:aws:iam::123456789012:role/athena"
    customer_content_encryption_kms_key          = "arn:aws:kms:us-east-1:123456789012:key/22222222-2222-2222-2222-222222222222"
    identity_center_configuration                = { identity_center_instance_arn = "arn:aws:sso:::instance/ssoins-1234567890abcdef" }
    query_results_s3_access_grants_configuration = {}
    monitoring_configuration = {
      cloud_watch_logging = { log_group = "/athena/spark", log_types = { SPARK_DRIVER = ["STDOUT", "STDERR"] } }
      managed_logging     = { enabled = false }
      s3_logging          = { log_location = "s3://logs-bucket/athena/" }
    }
  }

  assert {
    condition     = one(aws_athena_workgroup.default[0].configuration[0].monitoring_configuration[0].cloud_watch_logging_configuration[0].log_type).key == "SPARK_DRIVER"
    error_message = "CloudWatch log types should be set."
  }

  assert {
    condition     = aws_athena_workgroup.default[0].configuration[0].query_results_s3_access_grants_configuration[0].authentication_type == "DIRECTORY_IDENTITY"
    error_message = "S3 access grants should use directory identity by default."
  }
}
