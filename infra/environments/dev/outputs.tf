output "vpc_id" {
  description = "ID of the dev VPC"
  value       = module.networking.vpc_id
}

output "web_alb_dns_name" {
  description = "Public DNS name of the internet-facing load balancer"
  value       = module.load_balancing.web_alb_dns_name
}

output "attachments_bucket_name" {
  description = "Name of the bucket that stores job attachments"
  value       = module.storage.bucket_id
}
