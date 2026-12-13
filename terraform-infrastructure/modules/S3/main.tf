# Get AWS Account ID
# Retrieves the AWS account ID of the currently authenticated AWS user.
data "aws_caller_identity" "current" {}


# S3 Bucket
# Creates an S3 bucket in the Hyderabad region for DR application data.
resource "aws_s3_bucket" "main" {
  bucket = "${var.name_prefix}-hyderabad-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "${var.name_prefix}-hyderabad-bucket"
  }
}


# S3 Bucket Versioning
# Enables versioning to maintain multiple versions of uploaded objects.
# Helps recover previous versions if an object is accidentally deleted or overwritten.
resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = "Enabled"
  }
}


# S3 Bucket Server-Side Encryption
# Enables default AES256 encryption for objects stored in the S3 bucket.
resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# S3 Bucket Public Access Block
# Blocks all public access to protect the bucket and its objects.
resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# S3 Bucket Lifecycle Configuration
# Automatically transitions older objects to cost-effective storage classes.
resource "aws_s3_bucket_lifecycle_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    id     = "transition-old-objects"
    status = "Enabled"

    # Applies this lifecycle rule to all objects in the bucket.
    filter {}

    # Transitions objects to Standard-IA after 30 days.
    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    # Transitions objects to Glacier after 90 days.
    transition {
      days          = 90
      storage_class = "GLACIER"
    }
  }
}