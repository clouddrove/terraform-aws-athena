## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| athena\_kms\_key | Use an existing KMS key for Athena if `create_workgroup_kms_key` is `false`. | `string` | `null` | no |
| athena\_s3\_bucket\_id | Use an existing S3 bucket for Athena query results if `create_s3_bucket` is `false`. | `string` | `null` | no |
| bucket\_acl | Canned ACL to apply to the S3 bucket. | `string` | `null` | no |
| bucket\_force\_destroy | A boolean that indicates all objects should be deleted from the bucket so that the bucket can be destroyed without error. These objects are not recoverable. | `bool` | `false` | no |
| bucket\_label\_order | Label order, e.g. `name`,`application` for S3 Bucket. | `list(any)` | <pre>[<br>  "name"<br>]</pre> | no |
| bucket\_name | name of s3 bucket | `string` | `"athena-bucket"` | no |
| bucket\_versioning | Enable Versioning of S3. | `bool` | `true` | no |
| bytes\_scanned\_cutoff\_per\_query | Integer for the upper data usage limit (cutoff) for the amount of bytes a single query in a workgroup is allowed to scan. Must be at least 10485760. | `number` | `null` | no |
| capacity\_reservations | Map of Athena capacity reservations. `target_dpus` must be at least 24. Reserved capacity is billed while it exists. | <pre>map(object({<br>    target_dpus = number<br>  }))</pre> | `{}` | no |
| create\_database\_kms\_key | Enable the creation of a KMS key used by Athena database. | `bool` | `true` | no |
| create\_s3\_bucket | Conditionally create S3 bucket. | `bool` | `true` | no |
| create\_workgroup\_kms\_key | Enable the creation of a KMS key used by Athena workgroup. | `bool` | `true` | no |
| customer\_content\_encryption\_kms\_key | KMS key used to encrypt the user's data stores in Athena. Applies to the PySpark engine for Athena notebooks. | `string` | `null` | no |
| data\_catalogs | Map of Athena data catalogs and related configuration. `type` is one of `LAMBDA`, `GLUE` or `HIVE`. | <pre>map(object({<br>    description = string<br>    type        = string<br>    parameters  = map(string)<br>  }))</pre> | `{}` | no |
| databases | Map of Athena databases and related configuration, keyed by database name. `encryption_configuration.kms_key` is only used when the module does not create the database KMS key (`create_database_kms_key = false`). | <pre>map(object({<br>    comment               = optional(string)<br>    properties            = optional(map(string))<br>    workgroup             = optional(string)<br>    expected_bucket_owner = optional(string)<br>    force_destroy         = optional(bool, false)<br>    acl_configuration = optional(object({<br>      s3_acl_option = string<br>    }))<br>    encryption_configuration = optional(object({<br>      encryption_option = string<br>      kms_key           = optional(string)<br>    }))<br>  }))</pre> | `{}` | no |
| deletion\_window\_in\_days | Duration in days after which the key is deleted after destruction of the resource. | `number` | `7` | no |
| enable\_minimum\_encryption\_configuration | Whether to enforce a minimum level of encryption for query and calculation results written to Amazon S3. | `bool` | `null` | no |
| enabled | Set to false to prevent the module from creating AWS Athena related resources. | `bool` | `false` | no |
| enforce\_workgroup\_configuration | Boolean whether the settings for the workgroup override client-side settings. | `bool` | `true` | no |
| environment | Environment (e.g. `prod`, `dev`, `staging`). | `string` | `""` | no |
| execution\_role | ARN of the IAM role used to access user resources in notebook sessions and IAM Identity Center enabled workgroups. Required for the latter. | `string` | `null` | no |
| identity\_center\_configuration | IAM Identity Center configuration of the workgroup. Also requires `execution_role`. | <pre>object({<br>    enable_identity_center       = optional(bool, true)<br>    identity_center_instance_arn = optional(string)<br>  })</pre> | `null` | no |
| kms\_key\_enabled | Whether to create the Athena database KMS key. Has no effect on the workgroup key; see `create_workgroup_kms_key`. | `bool` | `true` | no |
| label\_order | Label order, e.g. `name`,`application`. | `list(any)` | `[]` | no |
| managed\_query\_results\_configuration | Store query results in Athena owned storage. When enabled, the workgroup's S3 output location, encryption and ACL settings are not used. | <pre>object({<br>    enabled = optional(bool, true)<br>    kms_key = optional(string)<br>  })</pre> | `null` | no |
| managedby | ManagedBy, eg 'CloudDrove'. | `string` | `"hello@clouddrove.com"` | no |
| monitoring\_configuration | Log delivery configuration of the workgroup. Applies to the Apache Spark engine only. `log_types` maps a worker type to its log types, e.g. `{ SPARK_DRIVER = ["STDOUT"] }`. | <pre>object({<br>    cloud_watch_logging = optional(object({<br>      enabled                = optional(bool, true)<br>      log_group              = optional(string)<br>      log_stream_name_prefix = optional(string)<br>      log_types              = optional(map(set(string)), {})<br>    }))<br>    managed_logging = optional(object({<br>      enabled = optional(bool, true)<br>      kms_key = optional(string)<br>    }))<br>    s3_logging = optional(object({<br>      enabled      = optional(bool, true)<br>      kms_key      = optional(string)<br>      log_location = optional(string)<br>    }))<br>  })</pre> | `null` | no |
| multi\_region | Indicates whether the KMS key is a multi-Region (true) or regional (false) key. | `bool` | `true` | no |
| name | Name  (e.g. `app` or `cluster`). | `string` | `""` | no |
| named\_queries | Map of Athena named queries and related configuration. `database` is a key of `databases` or the name of an existing database. | <pre>map(object({<br>    database    = string<br>    query       = string<br>    description = optional(string)<br>  }))</pre> | `{}` | no |
| prepared\_statements | Map of Athena prepared statements, keyed by statement name. Names may not contain hyphens. | <pre>map(object({<br>    query_statement = string<br>    description     = optional(string)<br>  }))</pre> | `{}` | no |
| publish\_cloudwatch\_metrics\_enabled | Boolean whether Amazon CloudWatch metrics are enabled for the workgroup. | `bool` | `true` | no |
| query\_results\_s3\_access\_grants\_configuration | S3 Access Grants configuration for query results. Also requires `identity_center_configuration`. | <pre>object({<br>    enable_s3_access_grants  = optional(bool, true)<br>    create_user_level_prefix = optional(bool)<br>    authentication_type      = optional(string, "DIRECTORY_IDENTITY")<br>  })</pre> | `null` | no |
| repository | Terraform current module repo | `string` | `"https://github.com/clouddrove/terraform-aws-athena"` | no |
| requester\_pays\_enabled | Whether workgroup members can query data in Amazon S3 Requester Pays buckets. | `bool` | `false` | no |
| s3\_output\_path | The S3 bucket path used to store query results. | `string` | `""` | no |
| selected\_engine\_version | Requested Athena engine version, e.g. `Athena engine version 3`. AWS selects the version when unset. | `string` | `null` | no |
| tags | Additional tags (e.g. map(`BusinessUnit`,`XYZ`). | `map(any)` | `{}` | no |
| workgroup\_description | Description of the workgroup. | `string` | `null` | no |
| workgroup\_encryption\_option | Indicates whether Amazon S3 server-side encryption with Amazon S3-managed keys (SSE\_S3), server-side encryption with KMS-managed keys (SSE\_KMS), or client-side encryption with KMS-managed keys (CSE\_KMS) is used. | `string` | `"SSE_KMS"` | no |
| workgroup\_expected\_bucket\_owner | AWS account ID that you expect to be the owner of the query results S3 bucket. | `string` | `null` | no |
| workgroup\_force\_destroy | The option to delete the workgroup and its contents even if the workgroup contains any named queries. | `bool` | `false` | no |
| workgroup\_s3\_acl\_option | Canned ACL Athena sets on stored query results. The only valid value is `BUCKET_OWNER_FULL_CONTROL`. | `string` | `null` | no |
| workgroup\_state | State of the workgroup. Valid values are `ENABLED` or `DISABLED`. | `string` | `"ENABLED"` | no |

## Outputs

| Name | Description |
|------|-------------|
| bucket\_arn | ARN of S3 bucket created by the module. Empty when an existing bucket is used. |
| bucket\_id | ID of S3 bucket used by Athena. |
| capacity\_reservations | Map of newly created Athena capacity reservations. |
| data\_catalogs | Map of newly created Athena data catalogs. |
| database\_kms\_key\_arn | ARN of KMS key created by the module for Athena databases. |
| databases | Map of newly created Athena databases. |
| kms\_key\_arn | ARN of KMS key used by Athena workgroup. |
| named\_queries | Map of newly created Athena named queries. |
| prepared\_statements | Map of newly created Athena prepared statements. |
| workgroup\_arn | ARN of newly created Athena workgroup. |
| workgroup\_id | ID of newly created Athena workgroup. |

