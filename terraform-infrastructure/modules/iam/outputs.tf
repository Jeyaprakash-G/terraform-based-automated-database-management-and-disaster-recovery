# Output: Lambda IAM Role Name
# Returns the IAM role name created for Lambda.
output "lambda_role_name" {
  description = "Lambda execution IAM role name"
  value       = aws_iam_role.lambda_role.name
}


# Output: Lambda IAM Role ARN
# Returns the IAM role ARN to attach to the Lambda function.
output "lambda_role_arn" {
  description = "Lambda execution IAM role ARN"
  value       = aws_iam_role.lambda_role.arn
}
