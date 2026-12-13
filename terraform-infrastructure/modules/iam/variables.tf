variable "name_prefix" {
  description = "Prefix for naming IAM resources"
  type        = string
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  type        = string
}

variable "secret_arn" {
  description = "ARN of the Secrets Manager secret"
  type        = string
}

variable "success_topic_arn" {
  description = "ARN of the SNS success notification topic"
  type        = string
}

variable "failure_topic_arn" {
  description = "ARN of the SNS failure notification topic"
  type        = string
}