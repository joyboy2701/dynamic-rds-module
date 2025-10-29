# Conditional parameter group creation
resource "aws_rds_cluster_parameter_group" "this" {
  count = var.create_custom_parameter_group ? 1 : 0

  name        = coalesce(var.parameter_group_name, "${var.cluster_name}-param-group")
  family      = var.parameter_group_family
  description = "Custom parameter group for ${var.cluster_name}"

  dynamic "parameter" {
    for_each = var.db_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = try(parameter.value.apply_method, "immediate")
    }
  }
}
# Internet Gateway for VPC
resource "aws_internet_gateway" "test" {
  vpc_id = aws_vpc.test.id

  tags = {
    Name = "${var.cluster_name}-igw"
  }
}

# Route table for public subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.test.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.test.id
  }

  tags = {
    Name = "${var.cluster_name}-public-rt"
  }
}

# Associate subnets with route table
resource "aws_route_table_association" "public" {
  count = length(aws_subnet.test)

  subnet_id      = aws_subnet.test[count.index].id
  route_table_id = aws_route_table.public.id
}

# Create KMS key if needed
resource "aws_kms_key" "rds" {
  count               = var.create_kms_key && var.kms_key_id == "" ? 1 : 0
  description         = "KMS key for RDS cluster ${var.cluster_name}"
  enable_key_rotation = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions",
        Effect = "Allow",
        Principal = {
          AWS = [
            "arn:aws:iam::569023477847:user/Zubair", # ← KEEP Zubair access
            "arn:aws:iam::569023477847:root"
          ]
        },
        Action   = "kms:*",
        Resource = "*"
      },
      {
        Sid       = "Allow RDS Service to Use Key",
        Effect    = "Allow",
        Principal = { Service = "rds.amazonaws.com" },
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ],
        Resource = "*"
      }
    ]
  })
}


locals {
  kms_key = var.kms_key_id != "" ? var.kms_key_id : aws_kms_key.rds[0].arn
}

# IAM role for enhanced monitoring
resource "aws_iam_role" "monitoring" {
  name = "${var.cluster_name}-rds-monitoring"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "monitoring.rds.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "monitoring_attach" {
  role       = aws_iam_role.monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# DB subnet group
resource "aws_db_subnet_group" "this" {
  name       = "${var.cluster_name}-subnetgroup"
  subnet_ids = aws_subnet.test[*].id # ← using test subnets here
  tags = {
    Name = "${var.cluster_name}-subnetgroup"
  }
}
# ADD THIS: DB Parameter Group for instances
resource "aws_db_parameter_group" "instance" {
  count = var.create_custom_parameter_group ? 1 : 0

  name        = "${var.cluster_name}-instance-pg"
  family      = var.parameter_group_family
  description = "Instance parameter group for ${var.cluster_name}"

  dynamic "parameter" {
    for_each = var.db_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = try(parameter.value.apply_method, "immediate")
    }
  }

  tags = {
    Name = "${var.cluster_name}-instance-pg"
  }
}

# RDS Cluster
resource "aws_rds_cluster" "this" {
  cluster_identifier              = var.cluster_name
  engine                          = var.engine
  db_cluster_parameter_group_name = var.create_custom_parameter_group ? aws_rds_cluster_parameter_group.this[0].name : "default.aurora-mysql8.0"
  engine_version                  = var.engine_version
  apply_immediately               = true
  engine_mode                     = var.engine_mode
  database_name                   = var.database_name
  master_username                 = var.master_username
  master_password                 = var.master_password
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.test_rds.id]
  kms_key_id                      = local.kms_key
  storage_encrypted               = true
  skip_final_snapshot             = true
  backup_retention_period         = var.backup_retention_period
  preferred_backup_window         = var.preferred_backup_window
  preferred_maintenance_window    = var.preferred_maintenance_window
  monitoring_role_arn             = aws_iam_role.monitoring.arn
  monitoring_interval             = var.monitoring_interval

  # Serverless v2 uses "provisioned" engine mode with db.serverless instance class
  dynamic "serverlessv2_scaling_configuration" {
    for_each = var.use_serverless ? [1] : []
    content {
      min_capacity = var.serverless_min_capacity
      max_capacity = var.serverless_max_capacity
    }
  }


  # enabled_cloudwatch_logs_exports = var.enable_logging ? (
  #   contains(["aurora-mysql", "aurora"], var.engine) ? ["audit", "error", "general", "slowquery"] :
  #   var.engine == "aurora-postgresql" ? ["postgresql"] :
  #   [] # fallback for other engines
  # ) : []
  enabled_cloudwatch_logs_exports = var.enable_logging ? (
  var.engine == "aurora-mysql" ? ["audit", "error", "general", "slowquery"] :
  var.engine == "aurora-postgresql" ? ["postgresql"] :
  []
) : []

  tags = {
    Name = var.cluster_name
  }
}


# RDS Cluster Instances
resource "aws_rds_cluster_instance" "this" {
  count               = var.replica_count
  identifier          = "${var.cluster_name}-${count.index + 1}"
  cluster_identifier  = aws_rds_cluster.this.id
  apply_immediately   = true
  instance_class      = var.use_serverless ? "db.serverless" : var.instance_class
  engine              = var.engine
  engine_version      = var.engine_version
  publicly_accessible = true
  monitoring_role_arn = aws_iam_role.monitoring.arn
  monitoring_interval = var.monitoring_interval
  depends_on = [
    aws_rds_cluster.this,
    aws_internet_gateway.test,
    aws_route_table.public,
    aws_route_table_association.public
  ]
  db_parameter_group_name = var.create_custom_parameter_group ? aws_db_parameter_group.instance[0].name : null

}

# CloudWatch Event Rule for failure events
resource "aws_cloudwatch_log_group" "rds_logs" {
  count             = var.enable_logging ? 1 : 0 # ✅ USE COUNT
  name              = "/aws/rds/cluster/${var.cluster_name}"
  retention_in_days = 7
}

resource "aws_cloudwatch_event_rule" "rds_failures" {
  count       = var.enable_security_logging ? 1 : 0 # ✅ USE COUNT
  name        = "rds-failures-${var.cluster_name}"
  description = "Capture RDS cluster failures"
  event_pattern = jsonencode({
    source        = ["aws.rds"]
    "detail-type" = ["RDS DB Cluster Event", "RDS DB Instance Event"]
    detail = {
      EventCategories = ["failover", "failure", "configuration change", "notification"]
    }
  })
}

resource "aws_cloudwatch_event_target" "rds_failures_target" {
  count     = var.enable_security_logging ? 1 : 0            # ✅ USE COUNT
  rule      = aws_cloudwatch_event_rule.rds_failures[0].name # ✅ USE INDEX [0]
  target_id = "rds_failures_to_logs"
  arn       = aws_cloudwatch_log_group.rds_logs[0].arn # ✅ USE INDEX [0]
}


resource "aws_vpc" "test" {
  cidr_block = "10.0.0.0/16"

  # ADD THESE - CRITICAL FOR PUBLIC ACCESS
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.cluster_name}-vpc"
  }
}


resource "aws_subnet" "test" {
  count                   = 2
  vpc_id                  = aws_vpc.test.id
  cidr_block              = cidrsubnet(aws_vpc.test.cidr_block, 8, count.index)
  map_public_ip_on_launch = true
  availability_zone       = element(["us-east-1a", "us-east-1b"], count.index) # ✅ Add this line
}
locals {
  default_db_port = var.engine == "aurora-postgresql" ? 5432 : 3306
}

resource "aws_security_group" "test_rds" {
  name   = "rds_test_sg"
  vpc_id = aws_vpc.test.id
  ingress {
    from_port   = local.default_db_port
    to_port     = local.default_db_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # only for testing
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
