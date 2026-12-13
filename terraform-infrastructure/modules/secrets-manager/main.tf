# Generate Random Database Password
# Generates a secure random password for the RDS database.
resource "random_password" "db_password" {
  length           = 20
  special          = false
  upper            = true
  lower            = true
  numeric          = true
  override_special = ""
}


# Create AWS Secrets Manager Secret
# Creates a secret container to securely store RDS credentials.
resource "aws_secretsmanager_secret" "db_secret" {
  name = "${var.name_prefix}-rds-credentials"

  description = "RDS database credentials for Level5 DR project"

  tags = {
    Name = "${var.name_prefix}-rds-credentials"
  }
}


# Store Database Credentials in Secrets Manager
# Stores the database username and generated password in JSON format.
resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id = aws_secretsmanager_secret.db_secret.id

  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
  })
}