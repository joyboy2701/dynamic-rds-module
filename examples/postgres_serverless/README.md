# Aurora PostgreSQL Serverless Example

This example deploys an **Aurora PostgreSQL Serverless v2** cluster using the `database-cluster` Terraform module.

All environment-specific values are provided in the included `terraform.tfvars` file, so Terraform automatically picks them up.

---

## 🚀 How to Deploy

From the `examples/postgres_serverless` folder, run:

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

| Feature                           | Status |
| --------------------------------- | :----: |
| Aurora PostgreSQL 15.x            |    ✅   |
| Serverless v2 autoscaling         |    ✅   |
| KMS encryption                    |    ✅   |
| IAM authentication                |    ✅   |
| Custom DB parameter group         |    ✅   |
| CloudWatch logs (PostgreSQL logs) |    ✅   |
| Audit logs                        |    ✅   |

> PostgreSQL audit logs are included in the standard log parameters like `log_statement` and `log_min_duration_statement`.

---

## 📂 Example Files

| File               | Description                                      |
| ------------------ | ------------------------------------------------ |
| `main.tf`          | Calls the `database-cluster` module              |
| `variables.tf`     | Defines input variables for the example          |
| `terraform.tfvars` | Provides PostgreSQL Serverless-specific settings |

Terraform automatically loads `terraform.tfvars`; no extra CLI flags are required.

---

## 🔧 Example Configuration (`terraform.tfvars`)

```hcl
database_cluster = {
  cluster_name                  = "postgres-serverless-cluster"
  engine                        = "aurora-postgresql"
  engine_version                = "15.4"
  engine_mode                   = "provisioned" # Serverless v2 uses "provisioned"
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
  kms_key_id                    = ""          # leave blank to create a new KMS key
  enable_iam_auth               = true
  create_custom_parameter_group = true
  monitoring_interval           = 60

  # Serverless v2 settings
  use_serverless          = true
  serverless_min_capacity = 0.5
  serverless_max_capacity = 4.0
  instance_class          = "db.serverless"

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

* Aurora Serverless v2 clusters are always treated as `engine_mode = "provisioned"` internally by AWS.
* Capacity scales automatically between the defined `serverless_min_capacity` and `serverless_max_capacity`.
* Best suited for dev/test environments or cost-sensitive workloads.
* PostgreSQL log parameters (`log_statement`, `log_min_duration_statement`) are included in `db_parameters` for auditing and monitoring.

---

