output "cluster_id" {
  value       = aws_rds_cluster.this.id
  description = "RDS cluster ID"
}

output "cluster_endpoint" {
  value       = aws_rds_cluster.this.endpoint
  description = "RDS cluster endpoint"
}

output "reader_endpoint" {
  value       = aws_rds_cluster.this.reader_endpoint
  description = "RDS cluster reader endpoint"
}

output "kms_key_id" {
  value       = local.kms_key
  description = "KMS key used for encryption"
}
