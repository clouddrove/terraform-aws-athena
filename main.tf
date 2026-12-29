# Managed By : CloudDrove
# Copyright @ CloudDrove. All Right Reserved.

##-----------------------------------------------------------------------------
## Labels module callled that will be used for naming and tags.
##-----------------------------------------------------------------------------
module "labels" {
  source      = "clouddrove/labels/aws"
  version     = "1.3.1"
  name        = var.name
  environment = var.environment
  managedby   = var.managedby
  label_order = var.label_order
  repository  = var.repository
  extra_tags  = var.tags
}

locals {
  s3_bucket_id = var.create_s3_bucket ? try(module.s3_bucket.id, null) : var.athena_s3_bucket_id
  kms_key_arn  = var.create_workgroup_kms_key ? try(module.kms_workgroup.key_arn, null) : var.athena_kms_key

  # Athena rejects a customer-managed output location when managed query results are enabled.
  managed_query_results_enabled = try(var.managed_query_results_configuration.enabled, false)
}

##------------------------------------------------------------------------------
## S3 Bucket
##------------------------------------------------------------------------------
module "s3_bucket" {
  source        = "clouddrove/s3/aws"
  version       = "2.0.2"
  enabled       = var.enabled && var.create_s3_bucket
  name          = var.bucket_name
  label_order   = var.bucket_label_order
  versioning    = var.bucket_versioning
  acl           = var.bucket_acl
  force_destroy = var.bucket_force_destroy
  tags          = var.tags
}

##------------------------------------------------------------------------------
## KMS Encryption
##------------------------------------------------------------------------------
module "kms_workgroup" {
  source                  = "clouddrove/kms/aws"
  version                 = "1.3.4"
  enabled                 = var.enabled && var.create_workgroup_kms_key
  name                    = format("%s-workgroup-key", var.name)
  description             = "KMS key used by Athena workgroup"
  environment             = var.environment
  tags                    = var.tags
  deletion_window_in_days = var.deletion_window_in_days
  multi_region            = var.multi_region
}

module "kms_database" {
  source                  = "clouddrove/kms/aws"
  version                 = "1.3.4"
  enabled                 = var.enabled && var.create_database_kms_key && var.kms_key_enabled
  name                    = format("%s-database-key", var.name)
  description             = "KMS key used by Athena databases"
  environment             = var.environment
  tags                    = var.tags
  deletion_window_in_days = var.deletion_window_in_days
  multi_region            = var.multi_region
}

##------------------------------------------------------------------------------
## AWS Athena Resources
##------------------------------------------------------------------------------
resource "aws_athena_workgroup" "default" {
  count = var.enabled ? 1 : 0

  name        = module.labels.id
  description = var.workgroup_description
  state       = var.workgroup_state

  configuration {
    bytes_scanned_cutoff_per_query          = var.bytes_scanned_cutoff_per_query
    enable_minimum_encryption_configuration = var.enable_minimum_encryption_configuration
    enforce_workgroup_configuration         = var.enforce_workgroup_configuration
    execution_role                          = var.execution_role
    publish_cloudwatch_metrics_enabled      = var.publish_cloudwatch_metrics_enabled
    requester_pays_enabled                  = var.requester_pays_enabled

    dynamic "result_configuration" {
      for_each = local.managed_query_results_enabled ? [] : [true]
      content {
        expected_bucket_owner = var.workgroup_expected_bucket_owner
        output_location       = format("s3://%s/%s", local.s3_bucket_id, var.s3_output_path)

        encryption_configuration {
          encryption_option = var.workgroup_encryption_option
          kms_key_arn       = var.workgroup_encryption_option == "SSE_S3" ? null : local.kms_key_arn
        }

        dynamic "acl_configuration" {
          for_each = var.workgroup_s3_acl_option != null ? [true] : []
          content {
            s3_acl_option = var.workgroup_s3_acl_option
          }
        }
      }
    }

    dynamic "managed_query_results_configuration" {
      for_each = var.managed_query_results_configuration != null ? [var.managed_query_results_configuration] : []
      content {
        enabled = managed_query_results_configuration.value.enabled

        dynamic "encryption_configuration" {
          for_each = managed_query_results_configuration.value.kms_key != null ? [true] : []
          content {
            kms_key = managed_query_results_configuration.value.kms_key
          }
        }
      }
    }

    dynamic "engine_version" {
      for_each = var.selected_engine_version != null ? [true] : []
      content {
        selected_engine_version = var.selected_engine_version
      }
    }

    dynamic "customer_content_encryption_configuration" {
      for_each = var.customer_content_encryption_kms_key != null ? [true] : []
      content {
        kms_key = var.customer_content_encryption_kms_key
      }
    }

    dynamic "identity_center_configuration" {
      for_each = var.identity_center_configuration != null ? [var.identity_center_configuration] : []
      content {
        enable_identity_center       = identity_center_configuration.value.enable_identity_center
        identity_center_instance_arn = identity_center_configuration.value.identity_center_instance_arn
      }
    }

    dynamic "query_results_s3_access_grants_configuration" {
      for_each = var.query_results_s3_access_grants_configuration != null ? [var.query_results_s3_access_grants_configuration] : []
      content {
        authentication_type      = query_results_s3_access_grants_configuration.value.authentication_type
        create_user_level_prefix = query_results_s3_access_grants_configuration.value.create_user_level_prefix
        enable_s3_access_grants  = query_results_s3_access_grants_configuration.value.enable_s3_access_grants
      }
    }

    dynamic "monitoring_configuration" {
      for_each = var.monitoring_configuration != null ? [var.monitoring_configuration] : []
      content {
        dynamic "cloud_watch_logging_configuration" {
          for_each = monitoring_configuration.value.cloud_watch_logging != null ? [monitoring_configuration.value.cloud_watch_logging] : []
          content {
            enabled                = cloud_watch_logging_configuration.value.enabled
            log_group              = cloud_watch_logging_configuration.value.log_group
            log_stream_name_prefix = cloud_watch_logging_configuration.value.log_stream_name_prefix

            dynamic "log_type" {
              for_each = cloud_watch_logging_configuration.value.log_types
              content {
                key    = log_type.key
                values = log_type.value
              }
            }
          }
        }

        dynamic "managed_logging_configuration" {
          for_each = monitoring_configuration.value.managed_logging != null ? [monitoring_configuration.value.managed_logging] : []
          content {
            enabled = managed_logging_configuration.value.enabled
            kms_key = managed_logging_configuration.value.kms_key
          }
        }

        dynamic "s3_logging_configuration" {
          for_each = monitoring_configuration.value.s3_logging != null ? [monitoring_configuration.value.s3_logging] : []
          content {
            enabled      = s3_logging_configuration.value.enabled
            kms_key      = s3_logging_configuration.value.kms_key
            log_location = s3_logging_configuration.value.log_location
          }
        }
      }
    }
  }

  force_destroy = var.workgroup_force_destroy

  tags = module.labels.tags

  lifecycle {
    precondition {
      condition     = var.create_s3_bucket || local.managed_query_results_enabled || var.athena_s3_bucket_id != null
      error_message = "Set `athena_s3_bucket_id` when `create_s3_bucket` is false, unless managed query results are enabled."
    }
  }
}

resource "aws_athena_database" "default" {
  for_each   = var.enabled ? var.databases : {}
  name       = each.key
  bucket     = local.s3_bucket_id
  comment    = each.value.comment
  properties = each.value.properties
  workgroup  = each.value.workgroup

  dynamic "acl_configuration" {
    for_each = each.value.acl_configuration != null ? [true] : []
    content {
      s3_acl_option = each.value.acl_configuration.s3_acl_option
    }
  }

  dynamic "encryption_configuration" {
    for_each = each.value.encryption_configuration != null ? [true] : []
    content {
      encryption_option = each.value.encryption_configuration.encryption_option
      # The module-managed key keeps precedence: changing this argument forces the database to be replaced.
      kms_key = var.create_database_kms_key && var.kms_key_enabled ? module.kms_database.key_arn : each.value.encryption_configuration.kms_key
    }
  }

  expected_bucket_owner = each.value.expected_bucket_owner
  force_destroy         = each.value.force_destroy

  # `workgroup` may name the workgroup created above.
  depends_on = [aws_athena_workgroup.default]
}

resource "aws_athena_data_catalog" "default" {
  for_each    = var.enabled ? var.data_catalogs : {}
  name        = "${var.name}-${each.key}"
  description = each.value.description
  type        = each.value.type
  parameters  = each.value.parameters

  tags = merge(
    module.labels.tags,
    { Name = "${var.name}-${each.key}" }
  )
}

resource "aws_athena_named_query" "default" {
  for_each = var.enabled ? var.named_queries : {}

  name        = "${var.name}-${each.key}"
  workgroup   = aws_athena_workgroup.default[0].id
  database    = try(aws_athena_database.default[each.value.database].name, each.value.database)
  query       = each.value.query
  description = each.value.description
}

resource "aws_athena_prepared_statement" "default" {
  for_each = var.enabled ? var.prepared_statements : {}

  # Not prefixed with `var.name`: statement names cannot contain hyphens.
  name            = each.key
  workgroup       = aws_athena_workgroup.default[0].name
  query_statement = each.value.query_statement
  description     = each.value.description
}

resource "aws_athena_capacity_reservation" "default" {
  for_each = var.enabled ? var.capacity_reservations : {}

  name        = "${var.name}-${each.key}"
  target_dpus = each.value.target_dpus

  tags = merge(
    module.labels.tags,
    { Name = "${var.name}-${each.key}" }
  )
}
