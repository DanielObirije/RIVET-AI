resource "aws_lb" "web" {
  name = "webALB"
  internal = false
  load_balancer_type = "application"
  security_groups = [var.security_group_app_id]
  subnets = var.public_subnets_ids
}


resource "aws_lb" "app" {
  name = "webALB"
  internal = true
  load_balancer_type = "application"
  security_groups = [var.security_group_web_id]
  subnets = var.private_subnets_ids
}