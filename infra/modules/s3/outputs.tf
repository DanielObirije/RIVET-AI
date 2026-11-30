output "bucket_id" {
  description = "Name of the attachments bucket"
  value       = aws_s3_bucket.attachments.id
}

output "bucket_arn" {
  description = "ARN of the attachments bucket"
  value       = aws_s3_bucket.attachments.arn
}
