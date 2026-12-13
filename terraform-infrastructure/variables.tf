# =====================================================
# PROJECT CONFIGURATION
# =====================================================

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "Level5-DR"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "DR"
}


# =====================================================
# AWS REGION CONFIGURATION
# =====================================================

variable "primary_region" {
  description = "Primary DR application region"
  type        = string
  default     = "ap-south-2"
}

variable "replica_region" {
  description = "Cross-region RDS replica region"
  type        = string
  default     = "us-east-1"
}


# =====================================================
# VPC CONFIGURATION
# =====================================================

variable "vpc_cidr" {
  description = "CIDR block for Hyderabad VPC"
  type        = string
  default     = "10.2.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks"
  type        = list(string)

  default = [
    "10.2.1.0/24",
    "10.2.2.0/24"
  ]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks"
  type        = list(string)

  default = [
    "10.2.11.0/24",
    "10.2.12.0/24"
  ]
}


# =====================================================
# RDS CONFIGURATION
# =====================================================

variable "db_name" {
  description = "MySQL database name"
  type        = string
  default     = "companydb"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "admin"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}


# =====================================================
# RDS REPLICA CONFIGURATION
# =====================================================

variable "replica_instance_class" {
  description = "Cross-region RDS replica instance class"
  type        = string
  default     = "db.t3.micro"
}


# =====================================================
# SNS CONFIGURATION
# =====================================================

variable "notification_email" {
  description = "Email address for SNS notifications"
  type        = string
}