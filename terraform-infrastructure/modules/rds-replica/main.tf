# --------------------------------------------------
# 1. Get Available Availability Zones
# --------------------------------------------------

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  replica_azs = slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )
}

# --------------------------------------------------
# 2. Create DR VPC in North Virginia
# --------------------------------------------------

resource "aws_vpc" "replica" {
  cidr_block           = var.dr_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-north-virginia-vpc"
    }
  )
}

# --------------------------------------------------
# 3. Create Private Subnets in Two AZs
# --------------------------------------------------

resource "aws_subnet" "replica_private" {
  count = 2

  vpc_id            = aws_vpc.replica.id
  cidr_block        = var.dr_private_subnet_cidrs[count.index]
  availability_zone = local.replica_azs[count.index]

  map_public_ip_on_launch = false

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-dr-private-${count.index + 1}"
    }
  )
}

# --------------------------------------------------
# 4. Create RDS DB Subnet Group
# --------------------------------------------------

resource "aws_db_subnet_group" "replica" {
  name = "${var.name_prefix}-north-virginia-subnet-group"

  subnet_ids = aws_subnet.replica_private[*].id

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-north-virginia-db-subnet-group"
    }
  )
}

# --------------------------------------------------
# 5. Create Security Group for Replica
# --------------------------------------------------

resource "aws_security_group" "replica" {
  name        = "${var.name_prefix}-north-virginia-rds-sg"
  description = "Security group for North Virginia RDS Replica"
  vpc_id      = aws_vpc.replica.id

  ingress {
    description = "MySQL access from primary VPC CIDR"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = [var.primary_vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-north-virginia-rds-sg"
    }
  )
}

# --------------------------------------------------
# 6. Create KMS Key in North Virginia
# --------------------------------------------------

resource "aws_kms_key" "rds_replica" {
  description             = "KMS key for Level5 DR RDS Read Replica"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = var.tags
}

# --------------------------------------------------
# 7. Create KMS Alias
# --------------------------------------------------

resource "aws_kms_alias" "rds_replica" {
  name          = "alias/${var.name_prefix}-rds-replica"
  target_key_id = aws_kms_key.rds_replica.key_id
}

# --------------------------------------------------
# 8. Create Cross-Region RDS Read Replica
# --------------------------------------------------

resource "aws_db_instance" "replica" {
  identifier = "${var.name_prefix}-north-virginia-replica"

  replicate_source_db = var.source_db_arn

  instance_class = var.replica_instance_class

  # Destination Region Encryption
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds_replica.arn

  # DR Network Configuration
  db_subnet_group_name   = aws_db_subnet_group.replica.name
  vpc_security_group_ids = [aws_security_group.replica.id]

  # Replica Configuration
  publicly_accessible        = false
  auto_minor_version_upgrade = true
  apply_immediately          = false
  backup_retention_period    = 1
  deletion_protection        = true
  skip_final_snapshot        = true

  copy_tags_to_snapshot = true

  tags = merge(
    var.tags,
    {
      Name = "${var.name_prefix}-north-virginia-replica"
      Role = "DR-Read-Replica"
    }
  )
}