# Output: Secrets Manager Secret ARN
# Returns the ARN of the secret containing RDS credentials.
output "secret_arn" {
  description = "ARN of the RDS credentials secret"
  value       = aws_secretsmanager_secret.db_secret.arn
}


# Output: Database Password
# Returns the randomly generated database password.
# This output is marked sensitive to prevent normal display.
output "db_password" {
  description = "Generated RDS database password"
  value       = random_password.db_password.result
  sensitive   = true
}