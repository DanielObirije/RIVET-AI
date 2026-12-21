output "queue_arn" {
  description = "ARN of the jobs queue"
  value       = aws_sqs_queue.jobs.arn
}

output "queue_url" {
  description = "URL of the jobs queue, used as SQS_QUEUE_URL by the API and worker"
  value       = aws_sqs_queue.jobs.url
}

output "queue_name" {
  description = "Name of the jobs queue, used as the QueueName dimension on its alarm"
  value       = aws_sqs_queue.jobs.name
}

output "visibility_timeout_seconds" {
  description = "Visibility timeout of the jobs queue, passed to the worker so both values stay equal"
  value       = aws_sqs_queue.jobs.visibility_timeout_seconds
}

output "dlq_arn" {
  description = "ARN of the dead-letter queue"
  value       = aws_sqs_queue.jobs_dlq.arn
}

output "dlq_url" {
  description = "URL of the dead-letter queue, for inspecting messages SQS gave up on"
  value       = aws_sqs_queue.jobs_dlq.url
}

output "dlq_name" {
  description = "Name of the dead-letter queue, used as the QueueName dimension on its alarm"
  value       = aws_sqs_queue.jobs_dlq.name
}
