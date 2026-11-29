output "security_group_app_id" {
  value = aws_security_group.app.id
}

output "security_group_web_id" {
  value = aws_security_group.web.id
}

output "public_subnets_ids" {
  value = aws_subnet.public_subnets[*].id
}

output "private_subnets_ids" {
  value = aws_subnet.private_subnets[*].id
}