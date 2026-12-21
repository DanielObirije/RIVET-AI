output "vpc_id" {
  description = "ID of the dev VPC"
  value       = module.networking.vpc_id
}

output "web_alb_dns_name" {
  description = "Public DNS name of the internet-facing load balancer"
  value       = module.alb.web_alb_dns_name
}

output "attachments_bucket_name" {
  description = "Name of the bucket that stores job attachments"
  value       = module.storage.bucket_id
}

output "web_url" {
  description = "URL the web tier is served from; the API answers under the same host at /api"
  value       = "http://${module.alb.web_alb_dns_name}"
}

output "database_endpoint" {
  description = "Host and port of the PostgreSQL instance the API and worker connect to"
  value       = module.rds.instance_endpoint
}

output "sqs_queue_url" {
  description = "URL of the job queue the API publishes to and the worker polls"
  value       = module.sqs.queue_url
}

output "ecr_repository_url" {
  description = "Registry to push the web, api and worker images to"
  value       = module.ecr.repository_url
}

output "ecs_cluster_name" {
  description = "Cluster the three services run in"
  value       = module.ecs-cluster.cluster_name
}

output "log_group_name" {
  description = "CloudWatch log group shared by all three services"
  value       = module.cloudwatch.log_group_name
}

output "ops_instance_id" {
  description = "ID of the private ops instance; use SSM Session Manager to reach it"
  value       = module.ec2.instance_id
}

output "ops_private_ip" {
  description = "Private IP of the ops instance that hosts the OTel Collector, Jaeger and Flagsmith"
  value       = module.ec2.private_ip
}
