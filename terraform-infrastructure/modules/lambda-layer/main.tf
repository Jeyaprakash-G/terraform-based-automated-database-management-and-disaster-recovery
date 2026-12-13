# =====================================================
# PACKAGE PYMYSQL LAMBDA LAYER
# =====================================================

data "archive_file" "lambda_layer_package" {
  type = "zip"

  # Preserve python/ directory inside ZIP.
  source_dir = path.module

  # Exclude Terraform files and Python cache.
  excludes = [
    "main.tf",
    "variables.tf",
    "outputs.tf",
    "versions.tf",
    "*.zip",
    "**/__pycache__/**",
    "**/*.pyc"
  ]

  # Generate ZIP inside Terraform working directory.
  output_path = "${path.root}/.terraform/${var.name_prefix}-pymysql-layer.zip"
}


# =====================================================
# CREATE AWS LAMBDA LAYER
# =====================================================

resource "aws_lambda_layer_version" "pymysql" {
  layer_name = "${var.name_prefix}-pymysql-layer"

  filename         = data.archive_file.lambda_layer_package.output_path
  source_code_hash = data.archive_file.lambda_layer_package.output_base64sha256

  compatible_runtimes = [
    "python3.12"
  ]

  description = "PyMySQL dependency for Level5 DR CSV processor"
}