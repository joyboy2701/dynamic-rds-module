module "database_cluster" {
  source = "./modules/database-cluster"

  cluster_name   = var.database_cluster.cluster_name
  engine         = var.database_cluster.engine
  engine_version = var.database_cluster.engine_version
  engine_mode    = var.database_cluster.engine_mode
  # subnet_ids                    = var.database_cluster.subnet_ids
  # vpc_security_group_ids        = var.database_cluster.vpc_security_group_ids
  database_name                = var.database_cluster.database_name
  use_serverless               = var.database_cluster.use_serverless
  master_username              = var.database_cluster.master_username
  master_password              = var.database_cluster.master_password
  backup_retention_period      = var.database_cluster.backup_retention_period
  preferred_backup_window      = var.database_cluster.preferred_backup_window
  preferred_maintenance_window = var.database_cluster.preferred_maintenance_window
  replica_count                = var.database_cluster.replica_count
  serverless_min_capacity      = var.database_cluster.serverless_min_capacity
  serverless_max_capacity      = var.database_cluster.serverless_max_capacity
  enable_logging               = var.database_cluster.enable_logging
  enable_security_logging      = var.database_cluster.enable_security_logging
  create_kms_key               = var.database_cluster.create_kms_key
  kms_key_id                   = var.database_cluster.kms_key_id
  enable_iam_auth              = var.database_cluster.enable_iam_auth
  monitoring_interval          = var.database_cluster.monitoring_interval
  instance_class               = var.database_cluster.instance_class

  create_custom_parameter_group = var.database_cluster.create_custom_parameter_group
  db_parameters                 = var.database_cluster.db_parameters
  parameter_group_family        = var.database_cluster.parameter_group_family
}
