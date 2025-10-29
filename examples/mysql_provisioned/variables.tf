variable "cluster_name" {
  description = "Name of the Aurora cluster"
  type        = string
}

variable "engine" {
  description = "Database engine (aurora-mysql or aurora-postgresql)"
  type        = string
}

variable "engine_version" {
  description = "Aurora engine version"
  type        = string
}

variable "engine_mode" {
  description = "Cluster engine mode (provisioned)"
  type        = string
  default     = "provisioned"
}

variable "database_name" {
  description = "Initial database name"
  type        = string
}

variable "master_username" {
  description = "Master DB username"
  type        = string
}

variable "master_password" {
  description = "Master DB password"
  type        = string
  sensitive   = true
}

variable "use_serverless" {
  description = "Enable Aurora Serverless v2"
  type        = bool
  default     = false
}

# variable "serverless_min_capacity" {
#   description = "Minimum ACU capacity when using Serverless v2"
#   type        = number
#   default     = null
# }

# variable "serverless_max_capacity" {
#   description = "Maximum ACU capacity when using Serverless v2"
#   type        = number
#   default     = null
# }

variable "replica_count" {
  description = "Number of read replicas"
  type        = number
  default     = 1
}

variable "backup_retention_period" {
  description = "Days to retain automated backups"
  type        = number
  default     = 7
}

variable "preferred_backup_window" {
  description = "Backup window (UTC)"
  type        = string
  default     = "07:00-09:00"
}

variable "preferred_maintenance_window" {
  description = "Maintenance window (UTC)"
  type        = string
  default     = "Mon:00:00-Mon:03:00"
}

variable "enable_logging" {
  description = "Enable general database logging"
  type        = bool
  default     = false
}

variable "enable_security_logging" {
  description = "Enable security audit logging"
  type        = bool
  default     = false
}

variable "create_kms_key" {
  description = "Create a new KMS key for encryption"
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "KMS key ARN to use (if create_kms_key = false)"
  type        = string
  default     = null
}

variable "enable_iam_auth" {
  description = "Enable IAM authentication for database"
  type        = bool
  default     = false
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds"
  type        = number
  default     = 60
}

variable "instance_class" {
  description = "DB instance class (use db.serverless for Serverless v2)"
  type        = string
  default     = null
}

variable "create_custom_parameter_group" {
  description = "Whether to create a custom parameter group"
  type        = bool
  default     = false
}

variable "parameter_group_family" {
  description = "Parameter group family based on DB engine"
  type        = string
  default     = "aurora-mysql8.0"
}

variable "db_parameters" {
  description = "Custom DB parameters for the parameter group"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = []
}
