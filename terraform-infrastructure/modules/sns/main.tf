# SNS Topic for Success Notifications
resource "aws_sns_topic" "success" {
  name = "${var.name_prefix}-success-notification"

  tags = {
    Name = "${var.name_prefix}-success-notification"
  }
}


# SNS Topic for Failure Notifications
resource "aws_sns_topic" "failure" {
  name = "${var.name_prefix}-failure-notification"

  tags = {
    Name = "${var.name_prefix}-failure-notification"
  }
}


# Email Subscription for Success Notifications
resource "aws_sns_topic_subscription" "success_email" {
  topic_arn = aws_sns_topic.success.arn
  protocol  = "email"
  endpoint  = var.notification_email
}


# Email Subscription for Failure Notifications
resource "aws_sns_topic_subscription" "failure_email" {
  topic_arn = aws_sns_topic.failure.arn
  protocol  = "email"
  endpoint  = var.notification_email
}