# Success SNS Topic ARN
output "success_topic_arn" {
  description = "ARN of the SNS success notification topic"
  value       = aws_sns_topic.success.arn
}


# Failure SNS Topic ARN
output "failure_topic_arn" {
  description = "ARN of the SNS failure notification topic"
  value       = aws_sns_topic.failure.arn
}


# Success SNS Topic Name
output "success_topic_name" {
  description = "Name of the success notification topic"
  value       = aws_sns_topic.success.name
}


# Failure SNS Topic Name
output "failure_topic_name" {
  description = "Name of the failure notification topic"
  value       = aws_sns_topic.failure.name
}