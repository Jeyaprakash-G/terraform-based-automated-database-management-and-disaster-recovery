output "vpc_id" {
  description = "ID of the Hyderabad DR VPC"
  value       = aws_vpc.main.id
}

output "vpc_arn" {
  description = "ARN of the Hyderabad DR VPC"
  value       = aws_vpc.main.arn
}

output "vpc_cidr" {
  description = "CIDR block of the Hyderabad DR VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

# Output: Lambda Security Group ID
# Returns the security group ID used by Lambda and RDS modules.
output "lambda_security_group_id" {
  description = "Lambda security group ID"
  value       = aws_security_group.lambda.id
}