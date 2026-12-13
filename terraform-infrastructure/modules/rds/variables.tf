# Variable: Resource Naming Prefix
# Used for naming RDS resources.
variable "name_prefix" {
  description = "Prefix for naming RDS resources"
  type        = string
}


# Variable: VPC ID
# Specifies the Hyderabad VPC where RDS will be deployed.
variable "vpc_id" {
  description = "Hyderabad VPC ID"
  type        = string
}


# Variable: Private Subnet IDs
# Specifies the private subnets for RDS deployment.
variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}


# Variable: Lambda Security Group ID
# Allows MySQL connections only from the Lambda security group.
variable "lambda_security_group_id" {
  description = "Lambda security group ID"
  type        = string
}


# Variable: Database Name
variable "db_name" {
  description = "MySQL database name"
  type        = string
}


# Variable: Database Username
variable "db_username" {
  description = "RDS master username"
  type        = string
}


# Variable: Database Password
# Receives the generated password from Secrets Manager module.
variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}


# Variable: RDS Instance Class
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
}


# Variable: Allocated Storage
variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
}