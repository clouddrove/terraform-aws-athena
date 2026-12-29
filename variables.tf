# Managed By : CloudDrove
# Copyright @ CloudDrove. All Right Reserved.

# ------------------------------------------------------------------------------
# Labels
# ------------------------------------------------------------------------------

variable "enabled" {
  type        = bool
  default     = false
  description = "Set to false to prevent the module from creating AWS Athena related resources."
}

variable "name" {
  type        = string
  default     = ""
  description = "Name  (e.g. `app` or `cluster`)."
}

variable "repository" {
  type        = string
  default     = "https://github.com/clouddrove/terraform-aws-athena"
  description = "Terraform current module repo"
}

variable "environment" {
  type        = string
  default     = ""
  description = "Environment (e.g. `prod`, `dev`, `staging`)."
}

variable "label_order" {
  type        = list(any)
  default     = []
  description = "Label order, e.g. `name`,`application`."
}

variable "managedby" {
  type        = string
  default     = "hello@clouddrove.com"
  description = "ManagedBy, eg 'CloudDrove'."
}

variable "tags" {
  type        = map(any)
  default     = {}
  description = "Additional tags (e.g. map(`BusinessUnit`,`XYZ`)."
}

# ------------------------------------------------------------------------------
# S3 Bucket
# ------------------------------------------------------------------------------

variable "bucket_label_order" {
  type        = list(any)
  default     = ["name"]
  description = "Label order, e.g. `name`,`application` for S3 Bucket."
}

variable "create_s3_bucket" {
  type        = bool
  default     = true
  description = "Conditionally create S3 bucket."
}

variable "bucket_name" {
  type        = string
  default     = "athena-bucket"
  description = "name of s3 bucket"
}

variable "bucket_versioning" {
  type        = bool
  default     = true
  description = "Enable Versioning of S3."
}

variable "bucket_acl" {
  type        = string
  default     = null
  description = "Canned ACL to apply to the S3 bucket."
}

variable "bucket_force_destroy" {
  type        = bool
  default     = false
  description = "A boolean that indicates all objects should be deleted from the bucket so that the bucket can be destroyed without error. These objects are not recoverable."
}

# ------------------------------------------------------------------------------
# AWS KMS
# ------------------------------------------------------------------------------

variable "create_workgroup_kms_key" {
  description = "Enable the creation of a KMS key used by Athena workgroup."
  type        = bool
  default     = true
}

variable "create_database_kms_key" {
  description = "Enable the creation of a KMS key used by Athena database."
  type        = bool
  default     = true
}

variable "athena_kms_key" {
  description = "Use an existing KMS key for Athena if `create_workgroup_kms_key` is `false`."
  type        = string
  default     = null
}

variable "deletion_window_in_days" {
  type        = number
  default     = 7
  description = "Duration in days after which the key is deleted after destruction of the resource."
}

variable "kms_key_enabled" {
  type        = bool
  default     = true
  description = "Whether to create the Athena database KMS key. Has no effect on the workgroup key; see `create_workgroup_kms_key`."
}

variable "multi_region" {
  type        = bool
  default     = true
  description = "Indicates whether the KMS key is a multi-Region (true) or regional (false) key."
}

# ------------------------------------------------------------------------------
# AWS Athena
# ------------------------------------------------------------------------------

variable "athena_s3_bucket_id" {
  description = "Use an existing S3 bucket for Athena query results if `create_s3_bucket` is `false`."
  type        = string
  default     = null
}

variable "bytes_scanned_cutoff_per_query" {
  description = "Integer for the upper data usage limit (cutoff) for the amount of bytes a single query in a workgroup is allowed to scan. Must be at least 10485760."
  type        = number
  default     = null
}

variable "enforce_workgroup_configuration" {
  description = "Boolean whether the settings for the workgroup override client-side settings."
  type        = bool
  default     = true
}

variable "publish_cloudwatch_metrics_enabled" {
  description = "Boolean whether Amazon CloudWatch metrics are enabled for the workgroup."
  type        = bool
  default     = true
}

variable "workgroup_encryption_option" {
  description = "Indicates whether Amazon S3 server-side encryption with Amazon S3-managed keys (SSE_S3), server-side encryption with KMS-managed keys (SSE_KMS), or client-side encryption with KMS-managed keys (CSE_KMS) is used."
  type        = string
  default     = "SSE_KMS"
}

variable "s3_output_path" {
  description = "The S3 bucket path used to store query results."
  type        = string
  default     = ""
}

variable "workgroup_force_destroy" {
  description = "The option to delete the workgroup and its contents even if the workgroup contains any named queries."
  type        = bool
  default     = false
}

variable "workgroup_description" {
  description = "Description of the workgroup."
  type        = string
  default     = null
}

variable "workgroup_state" {
  description = "State of the workgroup. Valid values are `ENABLED` or `DISABLED`."
  type        = string
  default     = "ENABLED"
}

variable "workgroup_expected_bucket_owner" {
  description = "AWS account ID that you expect to be the owner of the query results S3 bucket."
  type        = string
  default     = null
}

variable "workgroup_s3_acl_option" {
  description = "Canned ACL Athena sets on stored query results. The only valid value is `BUCKET_OWNER_FULL_CONTROL`."
  type        = string
  default     = null
}

variable "enable_minimum_encryption_configuration" {
  description = "Whether to enforce a minimum level of encryption for query and calculation results written to Amazon S3."
  type        = bool
  default     = null
}

variable "requester_pays_enabled" {
  description = "Whether workgroup members can query data in Amazon S3 Requester Pays buckets."
  type        = bool
  default     = false
}

variable "selected_engine_version" {
  description = "Requested Athena engine version, e.g. `Athena engine version 3`. AWS selects the version when unset."
  type        = string
  default     = null
}

variable "execution_role" {
  description = "ARN of the IAM role used to access user resources in notebook sessions and IAM Identity Center enabled workgroups. Required for the latter."
  type        = string
  default     = null
}

variable "customer_content_encryption_kms_key" {
  description = "KMS key used to encrypt the user's data stores in Athena. Applies to the PySpark engine for Athena notebooks."
  type        = string
  default     = null
}

variable "managed_query_results_configuration" {
  description = "Store query results in Athena owned storage. When enabled, the workgroup's S3 output location, encryption and ACL settings are not used."
  type = object({
    enabled = optional(bool, true)
    kms_key = optional(string)
  })
  default = null
}

variable "identity_center_configuration" {
  description = "IAM Identity Center configuration of the workgroup. Also requires `execution_role`."
  type = object({
    enable_identity_center       = optional(bool, true)
    identity_center_instance_arn = optional(string)
  })
  default = null
}

variable "query_results_s3_access_grants_configuration" {
  description = "S3 Access Grants configuration for query results. Also requires `identity_center_configuration`."
  type = object({
    enable_s3_access_grants  = optional(bool, true)
    create_user_level_prefix = optional(bool)
    authentication_type      = optional(string, "DIRECTORY_IDENTITY")
  })
  default = null
}

variable "monitoring_configuration" {
  description = "Log delivery configuration of the workgroup. Applies to the Apache Spark engine only. `log_types` maps a worker type to its log types, e.g. `{ SPARK_DRIVER = [\"STDOUT\"] }`."
  type = object({
    cloud_watch_logging = optional(object({
      enabled                = optional(bool, true)
      log_group              = optional(string)
      log_stream_name_prefix = optional(string)
      log_types              = optional(map(set(string)), {})
    }))
    managed_logging = optional(object({
      enabled = optional(bool, true)
      kms_key = optional(string)
    }))
    s3_logging = optional(object({
      enabled      = optional(bool, true)
      kms_key      = optional(string)
      log_location = optional(string)
    }))
  })
  default = null
}

variable "databases" {
  description = "Map of Athena databases and related configuration, keyed by database name. `encryption_configuration.kms_key` is only used when the module does not create the database KMS key (`create_database_kms_key = false`)."
  type = map(object({
    comment               = optional(string)
    properties            = optional(map(string))
    workgroup             = optional(string)
    expected_bucket_owner = optional(string)
    force_destroy         = optional(bool, false)
    acl_configuration = optional(object({
      s3_acl_option = string
    }))
    encryption_configuration = optional(object({
      encryption_option = string
      kms_key           = optional(string)
    }))
  }))
  default = {}
}

variable "data_catalogs" {
  description = "Map of Athena data catalogs and related configuration. `type` is one of `LAMBDA`, `GLUE` or `HIVE`."
  type = map(object({
    description = string
    type        = string
    parameters  = map(string)
  }))
  default = {}
}

variable "named_queries" {
  description = "Map of Athena named queries and related configuration. `database` is a key of `databases` or the name of an existing database."
  type = map(object({
    database    = string
    query       = string
    description = optional(string)
  }))
  default = {}
}

variable "prepared_statements" {
  description = "Map of Athena prepared statements, keyed by statement name. Names may not contain hyphens."
  type = map(object({
    query_statement = string
    description     = optional(string)
  }))
  default = {}
}

variable "capacity_reservations" {
  description = "Map of Athena capacity reservations. `target_dpus` must be at least 24. Reserved capacity is billed while it exists."
  type = map(object({
    target_dpus = number
  }))
  default = {}
}
