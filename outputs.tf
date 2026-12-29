# Managed By : CloudDrove
# Copyright @ CloudDrove. All Right Reserved.

##------------------------------------------------------------------------------
## S3 Bucket Outputs
##------------------------------------------------------------------------------

output "bucket_id" {
  description = "ID of S3 bucket used by Athena."
  value       = local.s3_bucket_id
}

output "bucket_arn" {
  description = "ARN of S3 bucket created by the module. Empty when an existing bucket is used."
  value       = try(module.s3_bucket.arn, null)
}

##------------------------------------------------------------------------------
## KMS Encryption Outputs
##------------------------------------------------------------------------------

output "kms_key_arn" {
  description = "ARN of KMS key used by Athena workgroup."
  value       = local.kms_key_arn
}

output "database_kms_key_arn" {
  description = "ARN of KMS key created by the module for Athena databases."
  value       = module.kms_database.key_arn
}

##------------------------------------------------------------------------------
## AWS Athena Outputs
##------------------------------------------------------------------------------

output "workgroup_id" {
  description = "ID of newly created Athena workgroup."
  value       = try(aws_athena_workgroup.default[0].id, null)
}

output "workgroup_arn" {
  description = "ARN of newly created Athena workgroup."
  value       = try(aws_athena_workgroup.default[0].arn, null)
}

output "databases" {
  description = "Map of newly created Athena databases."
  value       = aws_athena_database.default
}

output "data_catalogs" {
  description = "Map of newly created Athena data catalogs."
  value       = aws_athena_data_catalog.default
}

output "named_queries" {
  description = "Map of newly created Athena named queries."
  value       = aws_athena_named_query.default
}

output "prepared_statements" {
  description = "Map of newly created Athena prepared statements."
  value       = aws_athena_prepared_statement.default
}

output "capacity_reservations" {
  description = "Map of newly created Athena capacity reservations."
  value       = aws_athena_capacity_reservation.default
}
