# Aurora PostgreSQL Provisioned Example

This example deploys an **Aurora PostgreSQL Provisioned** cluster using the `database-cluster` Terraform module.

All environment-specific values are provided in the included `terraform.tfvars` file, so Terraform automatically picks them up.

---

## 🚀 How to Deploy

From the `examples/postgres_provisioned` folder, run:

```bash
terraform init
terraform plan
terraform apply
```

To destroy the resources when done:

```bash
terraform destroy
```

> ⚠️ These resources incur AWS costs while running. Destroy them when no longer needed.

---

## ✅ Features Demonstrated

| Feature                      | Status |
| ---------------------------- | :----: |
| Aurora PostgreSQL 15.x       |    ✅   |
| Provisioned mode             |    ✅   |
| KMS encryption               |    ✅   |
| IAM authentication           |    ✅   |
| Custom DB parameter group    |    ✅   |
| CloudWatch logs (PostgreSQL) |    ✅   |
| Serverless v2                |   🚫   |

> Serverless-specific options are ignored for provisioned clusters.

---

## 📂 Example Files

| File               | Description                                       |
| ------------------ | ------------------------------------------------- |
| `main.tf`          | Calls the `database-cluster` module               |
| `variables.tf`     | Defines input variables for the example           |
| `terraform.tfvars` | Provides PostgreSQL Provisioned-specific settings |

Terraform automatically loads `terraform.tfvars`.

---

## 🔧 Example Configuration (`terraform.tfvars`)

```hcl
database_cluster = {
  cluster_name                  = "postgres-provisioned-cluster"
  engine                        = "aurora-postgresql"
  engine_version                = "15.4"
  engine_mode                   = "provisioned"
  database_name                 = "mypostgresdb"
  master_username               = "postgresadmin"
  master_password               = "SuperSecret123!"
  backup_retention_period       = 7
  preferred_backup_window       = "02:00-03:00"
  preferred_maintenance_window  = "sun:05:00-sun:06:00"
  replica_count                 = 1
  enable_logging                = true
  enable_security_logging       = true
  create_kms_key                = true
  kms_key_id                    = ""
  enable_iam_auth               = true
  create_custom_parameter_group = true
  monitoring_interval           = 60
  instance_class                = "db.t3.medium"

  # PostgreSQL-specific settings
  parameter_group_family = "aurora-postgresql15"

  # PostgreSQL log parameters
  db_parameters = [
    {
      name  = "log_statement"
      value = "all"
    },
    {
      name  = "log_min_duration_statement"
      value = "5000"
    }
  ]
}
```

---

## ℹ Notes

* Provisioned mode requires `instance_class` (e.g., `db.t3.medium`).
* Serverless-specific fields like `serverless_min_capacity` and `serverless_max_capacity` are ignored.
* Custom parameter group is optional; `db_parameters` must match the engine.
* CloudWatch logs include PostgreSQL logs.

---

## 📌 Module Call Example (`main.tf`)

```hcl
module "postgres_provisioned_cluster" {
  source = "../../modules/database-cluster"

  cluster_name                  = var.cluster_name
  engine                        = var.engine
  engine_version                = var.engine_version
  engine_mode                   = var.engine_mode
  database_name                 = var.database_name
  master_username               = var.master_username
  master_password               = var.master_password
  use_serverless                = var.use_serverless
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
```

