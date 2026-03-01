output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.vpc.id
}

output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.alb.dns_name
}

output "alb_url" {
  description = "The URL of the application"
  value       = "http://${aws_lb.alb.dns_name}"
}

output "db_endpoint" {
  description = "The endpoint of the RDS instance"
  value       = aws_db_instance.db_instance.endpoint
}

output "db_name" {
  description = "The name of the database"
  value       = aws_db_instance.db_instance.db_name
}

output "app_security_group_id" {
  description = "Security group ID for the application tier"
  value       = aws_security_group.app_security_group.id
}

output "acm_certificate_arn" {
  description = "The ARN of the ACM Certificate ARN."
  value       = aws_acm_certificate.acm.arn
}