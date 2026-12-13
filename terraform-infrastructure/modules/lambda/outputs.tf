# Output: Lambda Function ARN
# Returns the ARN of the deployed Lambda function.
output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.main.arn
}


# Output: Lambda Function Name
# Returns the name of the deployed Lambda function.
output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.main.function_name
}
