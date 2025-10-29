# Aurora MySQL Serverless Example

This example deploys an **Aurora MySQL Serverless v2** cluster using the `database-cluster` Terraform module.

All environment-specific values are provided in the included `terraform.tfvars` file — so Terraform automatically picks them up.

---

## 🚀 How to Deploy

From the `examples/mysql_serverless` folder, run:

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

| Feature                                     |              Status              |
| ------------------------------------------- | :------------------------------: |
| Aurora MySQL 8.x                            |                 ✅                |
| Serverless v2 autoscaling                   |                 ✅                |
| KMS encryption                              |                 ✅                |
| IAM authentication                          |                 ✅                |
| Custom DB parameter group                   |                 ✅                |
| CloudWatch logs (general, error, slowquery) |                 ✅                |
| Audit logs                                  | 🚫 Disabled for Serverless MySQL |

> Audit logs are excluded automatically for Serverless clusters to prevent CloudWatch errors like `Log group does not exist`.

---

## 📂 Example Files

| File               | Description                                 |
| ------------------ | ------------------------------------------- |
| `main.tf`          | Calls the `database-cluster` module         |
| `variables.tf`     | Defines input variables for the example     |
| `terraform.tfvars` | Provides MySQL Serverless-specific settings |

Terraform will automatically load `terraform.tfvars`; no extra CLI flags are required.

---

## 🔧 Example Configuration (`terraform.tfvars`)

```hcl
cluster_name   = "mysql-serverless-cluster"
engine         = "aurora-mysql"
engine_version = "8.0.mysql_aurora.3.04.0"
engine_mode    = "provisioned"

use_serverless         = true
instance_class         = "db.serverless"
serverless_min_capacity = 0.5
serverless_max_capacity = 8.0

database_name  = "mysqldb"
master_username = "admin"
master_password = "SuperSecret123!"

enable_logging          = true
enable_security_logging = true  # Audit logs are internally excluded for Serverless
tcreate_kms_key          = true
enable_iam_auth         = true
monitoring_interval     = 60
```

---

## ℹ Notes

* Aurora Serverless v2 clusters are always treated as `engine_mode = "provisioned"` internally by AWS.
* Capacity scales automatically between the defined `serverless_min_capacity` and `serverless_max_capacity`.
* Best suited for dev/test environments or cost-sensitive workloads.
