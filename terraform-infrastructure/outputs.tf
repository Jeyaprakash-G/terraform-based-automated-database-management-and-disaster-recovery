# =====================================================
# PROJECT OUTPUTS
# =====================================================

output "project_name" {
  description = "Project name"
  value       = var.project_name
}

output "deployment_region" {
  description = "Hyderabad DR region"
  value       = var.primary_region
}

output "replica_region" {
  description = "North Virginia replica region"
  value       = var.replica_region
}


# =====================================================
# VPC OUTPUTS
# =====================================================

output "vpc_id" {
  description = "Hyderabad VPC ID"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}


# =====================================================
# S3 OUTPUTS
# =====================================================

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = module.s3.bucket_name
}


# =====================================================
# RDS OUTPUTS
# =====================================================

output "rds_endpoint" {
  description = "Hyderabad RDS endpoint"
  value       = module.rds.rds_endpoint
}

output "rds_identifier" {
  description = "Hyderabad RDS identifier"
  value       = module.rds.rds_identifier
}


# =====================================================
# RDS REPLICA OUTPUTS
# =====================================================

output "rds_replica_endpoint" {
  description = "North Virginia replica endpoint"
  value       = module.rds_replica.replica_endpoint
}

output "rds_replica_identifier" {
  description = "North Virginia replica identifier"
  value       = module.rds_replica.replica_identifier
}


# =====================================================
# LAMBDA OUTPUTS
# =====================================================

output "lambda_function_name" {
  description = "CSV processor Lambda function name"
  value       = module.lambda.lambda_function_name
}

output "lambda_function_arn" {
  description = "CSV processor Lambda ARN"
  value       = module.lambda.lambda_function_arn
}


# =====================================================
# SNS OUTPUTS
# =====================================================

output "sns_success_topic_arn" {
  description = "SNS success topic ARN"
  value       = module.sns.success_topic_arn
}

output "sns_failure_topic_arn" {
  description = "SNS failure topic ARN"
  value       = module.sns.failure_topic_arn
}