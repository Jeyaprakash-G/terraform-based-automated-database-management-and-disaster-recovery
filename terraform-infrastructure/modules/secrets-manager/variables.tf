# Variable: Resource Naming Prefix
# Used to maintain consistent naming across AWS resources.
variable "name_prefix" {
  description = "Prefix for naming Secrets Manager resources"
  type        = string
}


# Variable: Database Username
# Specifies the master username for the RDS database.
variable "db_username" {
  description = "RDS database master username"
  type        = string
}