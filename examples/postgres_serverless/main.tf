module "postgres_serverless_cluster" {
  source = "../../modules/database-cluster"

  cluster_name                  = var.cluster_name
  engine                        = var.engine
  engine_version                = var.engine_version
  engine_mode                   = var.engine_mode
  database_name                 = var.database_name
  master_username               = var.master_username
  master_password               = var.master_password
  use_serverless                = var.use_serverless
  serverless_min_capacity       = var.serverless_min_capacity
  serverless_max_capacity       = var.serverless_max_capacity
  replica_count                 = var.replica_count
  instance_class                = var.instance_class
  backup_retention_period       = var.backup_retention_period
  preferred_backup_window       = var.preferred_backup_window
  preferred_maintenance_window  = var.preferred_maintenance_window
  enable_logging                = var.enable_logging
  enable_security_logging       = var.enable_security_logging
  create_kms_key                = var.create_kms_key
  kms_key_id                    = var.kms_key_id
  enable_iam_auth               = var.enable_iam_auth
  monitoring_interval           = var.monitoring_interval
  create_custom_parameter_group = var.create_custom_parameter_group
  parameter_group_family        = var.parameter_group_family
  db_parameters                 = var.db_parameters
}
