# Aurora MySQL Provisioned Example

This example deploys an **Aurora MySQL Provisioned** cluster using the `database-cluster` Terraform module.

All environment-specific values are provided in the included `terraform.tfvars` file — so Terraform automatically picks them up.

---

## 🚀 How to Deploy

From the `examples/mysql_provisioned` folder, run:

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

| Feature                                     | Status |
| ------------------------------------------- | :----: |
| Aurora MySQL 8.x                            |    ✅   |
| Provisioned instances                       |    ✅   |
| KMS encryption                              |    ✅   |
| IAM authentication                          |    ✅   |
| Custom DB parameter group                   |    ✅   |
| CloudWatch logs (general, error, slowquery) |    ✅   |
| Audit logs                                  |    ✅   |

> Audit logs are supported in **provisioned clusters** via `enabled_cloudwatch_logs_exports`.

---

## 📂 Example Files

| File               | Description                                  |
| ------------------ | -------------------------------------------- |
| `main.tf`          | Calls the `database-cluster` module          |
| `variables.tf`     | Defines input variables for the example      |
| `terraform.tfvars` | Provides MySQL Provisioned-specific settings |

Terraform will automatically load `terraform.tfvars`; no extra CLI flags are required.

---

## 🔧 Example Configuration (`terraform.tfvars`)

```hcl
cluster_name   = "mysql-provisioned-cluster"
engine         = "aurora-mysql"
engine_version = "8.0.mysql_aurora.3.04.0"
engine_mode    = "provisioned"

database_name                 = "mysqldb"
master_username               = "admin"
master_password               = "SuperSecret123!"

use_serverless                = false
replica_count                 = 1
instance_class                = "db.t3.medium"

backup_retention_period       = 7
preferred_backup_window       = "02:00-03:00"
preferred_maintenance_window  = "sun:05:00-sun:06:00"

enable_logging                = true
enable_security_logging       = true
create_kms_key                = true
kms_key_id                    = "" # leave blank to create new KMS
enable_iam_auth               = true
monitoring_interval           = 60

create_custom_parameter_group = true
parameter_group_family        = "aurora-mysql8.0"
db_parameters = [
  { name = "slow_query_log", value = "1" },
  { name = "general_log", value = "1" },
  { name = "log_output", value = "FILE" }
]
```

---

## ℹ Notes

* Provisioned clusters use fixed `instance_class` values (e.g., `db.t3.medium`).
* Audit logs are fully supported and enabled via `enabled_cloudwatch_logs_exports`.
* Best suited for production workloads where predictable capacity and performance are required.
