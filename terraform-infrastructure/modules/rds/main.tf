# =====================================================
# 1. RDS CUSTOMER MANAGED KMS KEY
# =====================================================

resource "aws_kms_key" "rds" {
  description             = "KMS key for Level5 DR Hyderabad RDS"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  tags = {
    Name = "${var.name_prefix}-rds-kms"
  }
}


# =====================================================
# 2. RDS KMS ALIAS
# =====================================================

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.name_prefix}-rds"
  target_key_id = aws_kms_key.rds.key_id
}


# =====================================================
# 3. RDS SECURITY GROUP
# =====================================================

resource "aws_security_group" "rds" {
  name        = "${var.name_prefix}-rds-sg"
  description = "Security group for Hyderabad DR RDS"
  vpc_id      = var.vpc_id

  # Allow MySQL connections only from Lambda SG.
  ingress {
    description     = "Allow MySQL access from Lambda"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.lambda_security_group_id]
  }

  # Allow outbound traffic.
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.name_prefix}-rds-sg"
  }
}


# =====================================================
# 4. RDS DB SUBNET GROUP
# =====================================================

resource "aws_db_subnet_group" "main" {
  name        = "${var.name_prefix}-rds-subnet-group"
  description = "Private subnet group for Hyderabad DR RDS"

  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.name_prefix}-rds-subnet-group"
  }
}


# =====================================================
# 5. RDS MYSQL DATABASE INSTANCE
# =====================================================

resource "aws_db_instance" "main" {
  identifier = "${var.name_prefix}-hyderabad-mysql"

  engine         = "mysql"
  instance_class = var.db_instance_class

  allocated_storage = var.db_allocated_storage
  storage_type      = "gp3"

  # Customer-managed KMS encryption.
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  port = 3306

  # Private subnet configuration.
  db_subnet_group_name = aws_db_subnet_group.main.name

  # Attach RDS security group.
  vpc_security_group_ids = [
    aws_security_group.rds.id
  ]

  publicly_accessible = false

  # Backup configuration.
  backup_retention_period = 1

  # Initial DR lab configuration.
  multi_az = false

  auto_minor_version_upgrade = true

  deletion_protection = false

  skip_final_snapshot = true

  copy_tags_to_snapshot = true

  tags = {
    Name = "${var.name_prefix}-hyderabad-mysql"
    Role = "DR-Database"
  }
}