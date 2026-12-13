# =====================================================
# LAMBDA LAYER OUTPUTS
# =====================================================

output "layer_arn" {

  description = "PyMySQL Lambda Layer ARN"

  value = aws_lambda_layer_version.pymysql.arn
}