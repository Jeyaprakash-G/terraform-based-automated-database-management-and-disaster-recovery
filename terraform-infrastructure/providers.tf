# Default AWS Provider – Hyderabad DR Region
provider "aws" {
  region = var.primary_region

  default_tags {
    tags = local.common_tags
  }
}

# AWS Provider – North Virginia
# Used exclusively for RDS Cross-Region Read Replica
provider "aws" {
  alias  = "north_virginia"
  region = var.replica_region

  default_tags {
    tags = local.common_tags
  }
}