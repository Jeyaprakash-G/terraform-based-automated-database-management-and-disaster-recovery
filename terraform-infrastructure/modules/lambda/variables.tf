variable "name_prefix" {
  description = "Project name prefix"
  type        = string
}

variable "lambda_role_arn" {
  description = "IAM execution role ARN"
  type        = string
}

variable "lambda_layer_arn" {
  description = "Lambda Layer ARN"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for Lambda"
  type        = list(string)
}

variable "lambda_security_group_id" {
  description = "Lambda security group ID"
  type        = string
}

variable "rds_endpoint" {
  description = "RDS database endpoint"
  type        = string
}

variable "db_name" {
  description = "Database name"
  type        = string
}

variable "secret_arn" {
  description = "Secrets Manager secret ARN"
  type        = string
}

variable "success_topic_arn" {
  description = "SNS success notification topic ARN"
  type        = string
}

variable "failure_topic_arn" {
  description = "SNS failure notification topic ARN"
  type        = string
}