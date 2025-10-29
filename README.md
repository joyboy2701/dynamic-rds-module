# Terraform Aurora RDS Cluster Module

This Terraform module provisions **Aurora RDS clusters** and is designed to be **dynamic and reusable** for different engines, deployment modes, and configurations.

---

## Features

* Supports **Aurora MySQL** and **Aurora PostgreSQL**.
* Deploys clusters in **Provisioned** or **Serverless v2** mode.
* Handles **KMS encryption**, **IAM authentication**, and **CloudWatch logging**.
* Supports **custom DB parameter groups**.
* Dynamically configures **Serverless scaling** when `use_serverless = true`.
* Automatically creates required **VPC, subnets, and security groups** if not provided.

---

## Usage

### Module Call Example

```hcl
module "database_cluster" {
  source = "./modules/database-cluster"

  cluster_name   = var.database_cluster.cluster_name
  engine         = var.database_cluster.engine
  engine_version = var.database_cluster.engine_version
  engine_mode    = var.database_cluster.engine_mode

  database_name                 = var.database_cluster.database_name
  master_username               = var.database_cluster.master_username
  master_password               = var.database_cluster.master_password

  use_serverless                = var.database_cluster.use_serverless
  replica_count                 = var.database_cluster.replica_count
  instance_class                = var.database_cluster.instance_class

  backup_retention_period       = var.database_cluster.backup_retention_period
  preferred_backup_window       = var.database_cluster.preferred_backup_window
  preferred_maintenance_window  = var.database_cluster.preferred_maintenance_window

  serverless_min_capacity       = var.database_cluster.serverless_min_capacity
  serverless_max_capacity       = var.database_cluster.serverless_max_capacity

  enable_logging                = var.database_cluster.enable_logging
  enable_security_logging       = var.database_cluster.enable_security_logging
  create_kms_key                = var.database_cluster.create_kms_key
  kms_key_id                    = var.database_cluster.kms_key_id
  enable_iam_auth               = var.database_cluster.enable_iam_auth
  monitoring_interval           = var.database_cluster.monitoring_interval

  create_custom_parameter_group = var.database_cluster.create_custom_parameter_group
  db_parameters                 = var.database_cluster.db_parameters
  parameter_group_family        = var.database_cluster.parameter_group_family
}
```

---

## Important Notes

1. **Dynamic Module**: Works for both MySQL and PostgreSQL in **Provisioned** or **Serverless v2** modes.
2. **Serverless v2**:

   * Must use `engine_mode = "provisioned"`.
   * Enable `use_serverless = true`.
   * Set `serverless_min_capacity` and `serverless_max_capacity` (ACUs).
   * Instance class must be `db.serverless`.
3. **Provisioned Mode**:

   * Use `use_serverless = false`.
   * Must specify `instance_class` (e.g., `db.t3.medium`).
   * `serverless_min_capacity` and `serverless_max_capacity` are ignored.
4. **Custom Parameter Groups**:

   * Optional, controlled via `create_custom_parameter_group`.
   * Parameter names must be compatible with the chosen engine.
5. **CloudWatch Logs**:

   * MySQL Provisioned supports: `audit`, `error`, `general`, `slowquery`.
   * MySQL Serverless supports: `error`, `general`, `slowquery` (audit disabled automatically).
   * PostgreSQL supports: `postgresql`.

---

## Example Configurations

### 1️⃣ MySQL Serverless

```hcl
database_cluster = {
  cluster_name   = "mysql-serverless-cluster"
  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.04.0"
  engine_mode    = "provisioned"

  database_name  = "mysqldb"
  master_username = "admin"
  master_password = "SuperSecret123!"
  use_serverless = true
  instance_class = "db.serverless"
  replica_count  = 1
  serverless_min_capacity = 0.5
  serverless_max_capacity = 8.0

  enable_logging          = true
  enable_security_logging = true
  create_kms_key          = true
  kms_key_id              = ""
  enable_iam_auth         = true
  monitoring_interval     = 60
  create_custom_parameter_group = true
  parameter_group_family        = "aurora-mysql8.0"
  db_parameters = [
    { name = "slow_query_log", value = "1" },
    { name = "general_log", value = "1" },
    { name = "log_output", value = "FILE" }
  ]
}
```

### 2️⃣ MySQL Provisioned

```hcl
database_cluster = {
  cluster_name   = "mysql-provisioned-cluster"
  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.04.0"
  engine_mode    = "provisioned"

  database_name                 = "mysqldb"
  master_username               = "admin"
  master_password               = "SuperSecret123!"
  replica_count                 = 1
  instance_class                = "db.t3.medium"
  enable_logging                = true
  enable_security_logging       = true
  create_kms_key                = true
  kms_key_id                    = ""
  enable_iam_auth               = true
  monitoring_interval           = 60
  create_custom_parameter_group = true
  parameter_group_family        = "aurora-mysql8.0"
  db_parameters = [
    { name = "slow_query_log", value = "1" },
    { name = "general_log", value = "1" },
    { name = "log_output", value = "FILE" },
    { name = "server_audit_logging", value = "1" }
  ]
}
```

### 3️⃣ PostgreSQL Serverless

```hcl
database_cluster = {
  cluster_name                  = "postgres-serverless-cluster"
  engine                        = "aurora-postgresql"
  engine_version                = "15.4"
  engine_mode                   = "provisioned"
  database_name                 = "mypostgresdb"
  master_username               = "postgresadmin"
  master_password               = "SuperSecret123!"
  use_serverless                 = true
  instance_class                 = "db.serverless"
  replica_count                  = 1
  serverless_min_capacity        = 0.5
  serverless_max_capacity        = 4.0

  enable_logging                = true
  enable_security_logging       = true
  create_kms_key                = true
  kms_key_id                    = ""
  enable_iam_auth               = true
  monitoring_interval           = 60
  create_custom_parameter_group = true
  parameter_group_family        = "aurora-postgresql15"
  db_parameters = [
    { name = "log_statement", value = "all" },
    { name = "log_min_duration_statement", value = "5000" }
  ]
}
```

### 4️⃣ PostgreSQL Provisioned

```hcl
database_cluster = {
  cluster_name                  = "postgres-provisioned-cluster"
  engine                        = "aurora-postgresql"
  engine_version                = "15.4"
  engine_mode                   = "provisioned"
  database_name                 = "mypostgresdb"
  master_username               = "postgresadmin"
  master_password               = "SuperSecret123!"
  instance_class                 = "db.t3.medium"
  replica_count                  = 1
  enable_logging                 = true
  enable_security_logging        = true
  create_kms_key                 = true
  kms_key_id                     = ""
  enable_iam_auth                = true
  monitoring_interval            = 60
  create_custom_parameter_group  = true
  parameter_group_family         = "aurora-postgresql15"
  db_parameters = [
    { name = "log_statement", value = "all" },
    { name = "log_min_duration_statement", value = "5000" }
  ]
}
```

---

## Outputs

| Name                   | Description                          |
| ---------------------- | ------------------------------------ |
| `cluster_id`           | RDS cluster identifier               |
| `endpoint`             | Primary cluster endpoint             |
| `reader_endpoint`      | Read replica endpoint                |
| `kms_key_arn`          | ARN of KMS key used                  |
| `parameter_group_name` | Name of the attached parameter group |
