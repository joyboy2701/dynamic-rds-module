variable "database_cluster" {
  description = "Configuration object for the RDS/Aurora cluster"
  type = object({
    cluster_name   = string
    engine         = string
    engine_version = string
    engine_mode    = string
    # subnet_ids                    = list(string)
    # vpc_security_group_ids        = list(string)
    database_name                 = string
    master_username               = string
    use_serverless                = optional(bool, false)
    master_password               = string
    backup_retention_period       = number
    preferred_backup_window       = string
    preferred_maintenance_window  = string
    replica_count                 = number
    serverless_min_capacity       = optional(number) # <-- optional now
    serverless_max_capacity       = optional(number) # <-- optional now
    enable_logging                = bool
    enable_security_logging       = bool
    create_kms_key                = bool
    kms_key_id                    = string
    enable_iam_auth               = bool
    monitoring_interval           = number
    instance_class                = optional(string)
    create_custom_parameter_group = optional(bool, false)
    db_parameters = optional(list(object({
      name         = string
      value        = string
      apply_method = optional(string, "immediate")
    })), [])
    parameter_group_family = optional(string, "aurora-mysql8.0")
  })
}
