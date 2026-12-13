variable "vpc_cidr" {
  description = "CIDR block for Hyderabad DR VPC"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for naming VPC resources"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
}