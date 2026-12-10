locals {
  prefix = "${var.project_name}-${var.environment}"

  jobs_queue_name = "${local.prefix}-jobs"
  jobs_dlq_name   = "${local.prefix}-jobs-dlq"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_sqs_queue" "jobs_dlq" {
  name = local.jobs_dlq_name

  message_retention_seconds = var.dlq_message_retention_seconds
  receive_wait_time_seconds = var.receive_wait_time_seconds
  sqs_managed_sse_enabled   = true

  tags = merge(local.common_tags, {
    Name = local.jobs_dlq_name
  })
}

resource "aws_sqs_queue" "jobs" {
  name = local.jobs_queue_name

  # must stay above the worker's 40s model timeout, or SQS redelivers a job that
  # is still running and the redelivery counts toward the DLQ threshold
  visibility_timeout_seconds = var.visibility_timeout_seconds

  message_retention_seconds = var.message_retention_seconds
  receive_wait_time_seconds = var.receive_wait_time_seconds
  sqs_managed_sse_enabled   = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.jobs_dlq.arn
    maxReceiveCount     = var.max_receive_count
  })

  tags = merge(local.common_tags, {
    Name = local.jobs_queue_name
  })
}

resource "aws_sqs_queue_redrive_allow_policy" "jobs_dlq" {
  queue_url = aws_sqs_queue.jobs_dlq.url

  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.jobs.arn]
  })
}
