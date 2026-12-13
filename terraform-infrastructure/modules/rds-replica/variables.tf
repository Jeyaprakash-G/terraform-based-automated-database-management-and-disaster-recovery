# --------------------------------------------------
# 1. Common Variables
# --------------------------------------------------

variable "name_prefix" {
  description = "Common naming prefix for DR resources"
  type        = string
}

variable "tags" {
  description = "Common tags for all DR resources"
  type        = map(string)
  default     = {}
}

# --------------------------------------------------
# 2. Primary RDS Configuration
# --------------------------------------------------

variable "source_db_arn" {
  description = "ARN of the primary RDS instance in Hyderabad"
  type        = string
}

variable "replica_instance_class" {
  description = "Instance class for North Virginia RDS replica"
  type        = string
  default     = "db.t3.micro"
}

# --------------------------------------------------
# 3. DR VPC Configuration
# --------------------------------------------------

variable "dr_vpc_cidr" {
  description = "CIDR block for North Virginia DR VPC"
  type        = string
  default     = "10.3.0.0/16"
}

# --------------------------------------------------
# 4. DR Private Subnet Configuration
# --------------------------------------------------

variable "dr_private_subnet_cidrs" {
  description = "Private subnet CIDRs for North Virginia DR VPC"
  type        = list(string)

  default = [
    "10.3.11.0/24",
    "10.3.12.0/24"
  ]

  validation {
    condition     = length(var.dr_private_subnet_cidrs) == 2
    error_message = "Exactly two private subnet CIDRs are required."
  }
}

# --------------------------------------------------
# 5. Primary VPC Configuration
# --------------------------------------------------

variable "primary_vpc_cidr" {
  description = "CIDR block of the primary Hyderabad VPC"
  type        = string
  default     = "10.2.0.0/16"
}