output "state_bucket_name" {
  description = "Name of the remote state bucket, used in the backend configuration"
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "ARN of the remote state bucket"
  value       = aws_s3_bucket.terraform_state.arn
}
