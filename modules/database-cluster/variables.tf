variable "cluster_name" {
  type        = string
  description = "The name of the RDS cluster"
}

variable "engine" {
  type        = string
  description = "Aurora engine: aurora-mysql or aurora-postgresql"
}

variable "engine_version" {
  type        = string
  description = "Aurora engine version"
}

variable "engine_mode" {
  type        = string
  description = "provisioned or serverless"
  default     = "provisioned"
}

variable "vpc_security_group_ids" {
  type        = list(string)
  description = "Security group IDs for RDS cluster"
  default     = [] # 👈 makes it optional
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for RDS subnet group"
  default     = [] # 👈 makes it optional
}


variable "database_name" {
  type        = string
  description = "Database name"
}

variable "master_username" {
  type        = string
  description = "Database master username"
}

variable "master_password" {
  type        = string
  description = "Database master password"
  sensitive   = true
}

variable "backup_retention_period" {
  type        = number
  description = "Backup retention period in days"
  default     = 7
}

variable "preferred_backup_window" {
  type        = string
  description = "Preferred backup window"
  default     = "02:00-03:00"
}

variable "preferred_maintenance_window" {
  type        = string
  description = "Preferred maintenance window"
  default     = "sun:05:00-sun:06:00"
}

variable "replica_count" {
  type        = number
  description = "Number of read replicas"
  default     = 1
}

variable "serverless_min_capacity" {
  type        = number
  description = "Serverless min ACU"
  default     = 0.5
}

variable "serverless_max_capacity" {
  type        = number
  description = "Serverless max ACU"
  default     = 8.0
}

variable "enable_logging" {
  type        = bool
  description = "Enable CloudWatch logs and failure event rules"
  default     = true
}

variable "create_kms_key" {
  type        = bool
  description = "Create a KMS key for encryption"
  default     = true
}

variable "kms_key_id" {
  type        = string
  description = "Optional existing KMS key ID"
  default     = ""
}

variable "enable_iam_auth" {
  type        = bool
  description = "Enable IAM DB authentication"
  default     = false
}

variable "monitoring_interval" {
  type        = number
  description = "Enhanced monitoring interval in seconds"
  default     = 60
}
variable "enable_security_logging" {
  description = "Enable RDS security logging and event rules"
  type        = bool
  default     = true
}
variable "use_serverless" {
  description = "Whether to use Aurora Serverless v2 (true) or provisioned instances (false)"
  type        = bool
  default     = false

  validation {
    condition = (
      !var.use_serverless ||
      (var.serverless_min_capacity != null && var.serverless_max_capacity != null)
    )
    error_message = "When use_serverless is true, serverless_min_capacity and serverless_max_capacity must be provided and cannot be null."
  }
}
variable "instance_class" {

  type = string
}
# Add these to your variables.tf
variable "create_custom_parameter_group" {
  description = "Whether to create a custom parameter group for the RDS cluster"
  type        = bool
  default     = false
}

variable "db_parameters" {
  description = "A list of DB parameters to apply to the cluster"
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = [
    {
      name  = "slow_query_log"
      value = "1"
    },
    {
      name  = "general_log"
      value = "1"
    },
    {
      name  = "log_output"
      value = "TABLE"
    },
    {
      name  = "server_audit_logging"
      value = "1"
    }
  ]
}

variable "parameter_group_name" {
  description = "Name of the custom parameter group (optional)"
  type        = string
  default     = ""
}

variable "parameter_group_family" {
  description = "The family of the DB cluster parameter group"
  type        = string
  default     = "aurora-mysql8.0"
}
variable "cloudwatch_log_types" {
  description = "List of CloudWatch log types to enable. If empty, uses engine-specific defaults"
  type        = list(string)
  default     = []
}