# Package Lambda Application Code
data "archive_file" "lambda_package" {
  type        = "zip"
  source_file = "${path.module}/app.py"
  output_path = "${path.module}/lambda-function.zip"
}


# Create Lambda Function
resource "aws_lambda_function" "main" {

  function_name = "${var.name_prefix}-csv-processor"

  role = var.lambda_role_arn

  filename = data.archive_file.lambda_package.output_path

  source_code_hash = data.archive_file.lambda_package.output_base64sha256

  handler = "app.lambda_handler"

  runtime = "python3.12"

  timeout = 60

  memory_size = 256

  layers = [var.lambda_layer_arn]


  # VPC Configuration
  vpc_config {
    subnet_ids = var.private_subnet_ids

    security_group_ids = [
      var.lambda_security_group_id
    ]
  }


  # Environment Variables
  environment {
    variables = {
      DB_HOST         = var.rds_endpoint
      DB_NAME         = var.db_name
      SECRET_ARN      = var.secret_arn
      SNS_SUCCESS_ARN = var.success_topic_arn
      SNS_FAILURE_ARN = var.failure_topic_arn
    }
  }


  tags = {
    Name = "${var.name_prefix}-csv-processor"
  }
}