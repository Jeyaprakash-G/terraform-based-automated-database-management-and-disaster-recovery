# Output: S3 Bucket Name
# Returns the name of the Hyderabad DR S3 bucket.
output "bucket_name" {
  description = "Hyderabad DR S3 bucket name"
  value       = aws_s3_bucket.main.bucket
}

# Output: S3 Bucket ARN
# Returns the Amazon Resource Name (ARN) of the S3 bucket.
output "bucket_arn" {
  description = "Hyderabad DR S3 bucket ARN"
  value       = aws_s3_bucket.main.arn
}