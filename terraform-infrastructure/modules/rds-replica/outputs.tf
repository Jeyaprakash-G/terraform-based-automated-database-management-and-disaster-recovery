# --------------------------------------------------
# 1. DR VPC Output
# --------------------------------------------------

output "replica_vpc_id" {
  description = "North Virginia DR VPC ID"
  value       = aws_vpc.replica.id
}

output "replica_vpc_cidr" {
  description = "North Virginia DR VPC CIDR"
  value       = aws_vpc.replica.cidr_block
}

# --------------------------------------------------
# 2. Private Subnet Outputs
# --------------------------------------------------

output "replica_private_subnet_ids" {
  description = "North Virginia private subnet IDs"
  value       = aws_subnet.replica_private[*].id
}

# --------------------------------------------------
# 3. DB Subnet Group Output
# --------------------------------------------------

output "replica_db_subnet_group" {
  description = "North Virginia RDS DB subnet group name"
  value       = aws_db_subnet_group.replica.name
}

# --------------------------------------------------
# 4. Security Group Output
# --------------------------------------------------

output "replica_security_group_id" {
  description = "North Virginia RDS security group ID"
  value       = aws_security_group.replica.id
}

# --------------------------------------------------
# 5. KMS Outputs
# --------------------------------------------------

output "replica_kms_key_arn" {
  description = "North Virginia KMS key ARN"
  value       = aws_kms_key.rds_replica.arn
}

output "replica_kms_alias" {
  description = "North Virginia KMS alias"
  value       = aws_kms_alias.rds_replica.name
}

# --------------------------------------------------
# 6. RDS Replica Outputs
# --------------------------------------------------

output "replica_endpoint" {
  description = "North Virginia RDS replica endpoint"
  value       = aws_db_instance.replica.endpoint
}

output "replica_identifier" {
  description = "North Virginia RDS replica identifier"
  value       = aws_db_instance.replica.identifier
}

output "replica_arn" {
  description = "North Virginia RDS replica ARN"
  value       = aws_db_instance.replica.arn
}