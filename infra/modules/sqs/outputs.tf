output "sqs_queue_arn" {
  description = "ARN of the job queue"
  value       = aws_sqs_queue.main.arn
}

output "sqs_queue_url" {
  description = "URL of the job queue, used as SQS_QUEUE_URL by the API and worker"
  value       = aws_sqs_queue.main.url
}

output "sqs_dlq_arn" {
  description = "ARN of the dead-letter queue"
  value       = aws_sqs_queue.dlq.arn
}
