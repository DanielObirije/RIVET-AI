locals {
  name = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

data "aws_region" "current" {}

data "aws_subnet" "ops" {
  id = var.ops_subnet_id
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Ubuntu

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "ops" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.ops_subnet_id
  vpc_security_group_ids      = [var.ops_security_group_id]
  iam_instance_profile        = var.iam_instance_profile_name
  monitoring                  = true
  associate_public_ip_address = false

  user_data = templatefile(
    "${path.module}/user-data.sh",
    {
      name                         = local.name
      region                       = data.aws_region.current.region
      compose_content              = file("${path.module}/docker-compose.yml")
      otel_config                  = file("${path.module}/otel-config.yaml")
      grafana_otlp_endpoint        = var.grafana_otlp_endpoint
      cloudflare_tunnel_secret_arn = var.cloudflare_tunnel_secret_arn
      grafana_otlp_auth_secret_arn = var.grafana_otlp_auth_secret_arn
      database_secret_arn          = var.database_secret_arn
      flagsmith_secret_arn         = var.flagsmith_secret_arn
    }
  )

  user_data_replace_on_change = true

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  lifecycle {
    ignore_changes = [
      ami
    ]
  }

  tags = merge(local.common_tags, {
    Name = "${local.name}-ops"
    Role = "ops"
  })
}

# state lives on a volume that outlives the instance, so replacing the instance
# with a new user_data or AMI does not drop Jaeger traces or Flagsmith state
resource "aws_ebs_volume" "ops_data" {
  availability_zone = data.aws_subnet.ops.availability_zone
  size              = var.data_volume_size
  type              = "gp3"
  encrypted         = true

  tags = merge(local.common_tags, {
    Name = "${local.name}-ops-data"
  })
}

resource "aws_volume_attachment" "ops_data" {
  device_name                    = "/dev/sdf"
  volume_id                      = aws_ebs_volume.ops_data.id
  instance_id                    = aws_instance.ops.id
  stop_instance_before_detaching = true
}
