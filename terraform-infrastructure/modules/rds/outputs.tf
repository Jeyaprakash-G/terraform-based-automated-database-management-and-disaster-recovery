# Output: RDS Endpoint
# Returns the database endpoint for Lambda connectivity.
output "rds_endpoint" {
  description = "RDS database endpoint"
  value       = aws_db_instance.main.address
}


# Output: RDS Port
# Returns the MySQL database port.
output "rds_port" {
  description = "RDS database port"
  value       = aws_db_instance.main.port
}


# Output: RDS ARN
# Returns the ARN of the RDS database instance.
output "rds_arn" {
  description = "RDS database ARN"
  value       = aws_db_instance.main.arn
}


# Output: RDS Identifier
# Returns the identifier of the RDS instance.
output "rds_identifier" {
  description = "RDS database identifier"
  value       = aws_db_instance.main.id
}
