output "instance_id" {
  description = "ID of the ops instance"
  value       = aws_instance.ops.id
}

output "private_ip" {
  description = "Private IP the API and worker send OTLP telemetry to"
  value       = aws_instance.ops.private_ip
}

output "data_volume_id" {
  description = "ID of the persistent data volume attached to the ops instance"
  value       = aws_ebs_volume.ops_data.id
}
