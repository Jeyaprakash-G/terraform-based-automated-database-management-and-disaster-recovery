# =====================================================
# 1. VPC MODULE
# =====================================================

module "vpc" {
  source = "./modules/vpc"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}


# =====================================================
# 2. S3 MODULE
# =====================================================

module "s3" {
  source = "./modules/S3"

  name_prefix = local.name_prefix
}


# =====================================================
# 3. SECRETS MANAGER MODULE
# =====================================================

module "secrets_manager" {
  source = "./modules/secrets-manager"

  name_prefix = local.name_prefix
  db_username = var.db_username
}


# =====================================================
# 4. SNS MODULE
# =====================================================

module "sns" {
  source = "./modules/sns"

  name_prefix        = local.name_prefix
  notification_email = var.notification_email
}


# =====================================================
# 5. RDS MODULE
# =====================================================

module "rds" {
  source = "./modules/rds"

  name_prefix = local.name_prefix

  vpc_id = module.vpc.vpc_id

  private_subnet_ids = module.vpc.private_subnet_ids

  lambda_security_group_id = module.vpc.lambda_security_group_id

  db_name              = var.db_name
  db_username          = var.db_username
  db_password          = module.secrets_manager.db_password
  db_instance_class    = var.db_instance_class
  db_allocated_storage = var.db_allocated_storage
}


# =====================================================
# 6. IAM MODULE
# =====================================================

module "iam" {
  source = "./modules/iam"

  name_prefix = local.name_prefix

  s3_bucket_arn = module.s3.bucket_arn

  secret_arn = module.secrets_manager.secret_arn

  success_topic_arn = module.sns.success_topic_arn

  failure_topic_arn = module.sns.failure_topic_arn
}


# =====================================================
# 7. LAMBDA LAYER MODULE
# =====================================================

module "lambda_layer" {
  source = "./modules/lambda-layer"

  name_prefix = local.name_prefix
}


# =====================================================
# 8. LAMBDA MODULE
# =====================================================

module "lambda" {
  source = "./modules/lambda"

  name_prefix = local.name_prefix

  lambda_role_arn = module.iam.lambda_role_arn

  lambda_layer_arn = module.lambda_layer.layer_arn

  private_subnet_ids = module.vpc.private_subnet_ids

  lambda_security_group_id = module.vpc.lambda_security_group_id

  rds_endpoint = module.rds.rds_endpoint

  db_name = var.db_name

  secret_arn = module.secrets_manager.secret_arn

  success_topic_arn = module.sns.success_topic_arn

  failure_topic_arn = module.sns.failure_topic_arn

  depends_on = [
    module.iam
  ]
}


# =====================================================
# 9. LAMBDA PERMISSION FOR S3
# =====================================================

resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = module.lambda.lambda_function_name
  principal     = "s3.amazonaws.com"
  source_arn    = module.s3.bucket_arn
}


# =====================================================
# 10. S3 EVENT NOTIFICATION
# =====================================================

resource "aws_s3_bucket_notification" "csv_upload" {
  bucket = module.s3.bucket_name

  lambda_function {
    lambda_function_arn = module.lambda.lambda_function_arn

    events = [
      "s3:ObjectCreated:*"
    ]

    filter_suffix = ".csv"
  }

  depends_on = [
    aws_lambda_permission.allow_s3_invoke
  ]
}


# =====================================================
# 11. CROSS-REGION RDS READ REPLICA
# =====================================================

module "rds_replica" {
  source = "./modules/rds-replica"

  providers = {
    aws = aws.north_virginia
  }

  name_prefix = local.name_prefix

  source_db_arn = module.rds.rds_arn

  replica_instance_class = var.replica_instance_class

  tags = local.common_tags
}