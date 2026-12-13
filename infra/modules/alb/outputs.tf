output "web_target_group_arn" {
  description = "Target group the web service registers its tasks with"
  value       = aws_lb_target_group.web.arn
}

output "app_target_group_arn" {
  description = "Target group the API service registers its tasks with"
  value       = aws_lb_target_group.app.arn
}

output "web_alb_arn" {
  description = "ARN of the internet-facing load balancer"
  value       = aws_lb.web.arn
}

output "web_alb_dns_name" {
  description = "Public DNS name of the internet-facing load balancer"
  value       = aws_lb.web.dns_name
}

output "web_listener_arn" {
  description = "ARN of the HTTP listener on the internet-facing load balancer"
  value       = aws_lb_listener.web.arn
}

output "app_alb_arn" {
  description = "ARN of the internal load balancer"
  value       = aws_lb.app.arn
}

output "app_alb_dns_name" {
  description = "Internal DNS name of the internal load balancer"
  value       = aws_lb.app.dns_name
}

output "app_listener_arn" {
  description = "ARN of the HTTP listener on the internal load balancer"
  value       = aws_lb_listener.app.arn
}

output "web_alb_arn_suffix" {
  description = "ARN suffix CloudWatch uses as the LoadBalancer dimension for the web tier"
  value       = aws_lb.web.arn_suffix
}

output "web_target_group_arn_suffix" {
  description = "ARN suffix CloudWatch uses as the TargetGroup dimension for the web tier"
  value       = aws_lb_target_group.web.arn_suffix
}

output "app_alb_arn_suffix" {
  description = "ARN suffix CloudWatch uses as the LoadBalancer dimension for the API tier"
  value       = aws_lb.app.arn_suffix
}

output "app_target_group_arn_suffix" {
  description = "ARN suffix CloudWatch uses as the TargetGroup dimension for the API tier"
  value       = aws_lb_target_group.app.arn_suffix
}
