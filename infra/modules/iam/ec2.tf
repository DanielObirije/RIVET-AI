data "aws_iam_policy_document" "ec2_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "ec2_read_secrets" {
  count = length(var.ops_read_secret_arns) > 0 ? 1 : 0

  statement {
    sid       = "ReadOpsSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = var.ops_read_secret_arns
  }
}

data "aws_iam_policy_document" "ec2_write_secrets" {
  count = length(var.ops_write_secret_arns) > 0 ? 1 : 0

  statement {
    sid       = "ReadWriteOpsGeneratedSecrets"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue", "secretsmanager:PutSecretValue"]
    resources = var.ops_write_secret_arns
  }
}

resource "aws_iam_role" "ec2" {
  name               = local.ec2_role_name
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = merge(local.common_tags, {
    Name = local.ec2_role_name
  })

  lifecycle {
    precondition {
      condition     = length(local.ec2_role_name) <= 64
      error_message = "IAM role names are capped at 64 characters, so project_name plus environment must fit in 45."
    }
  }
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = local.ec2_ssm_policy_arn
}

resource "aws_iam_role_policy" "ec2_read_secrets" {
  count = length(var.ops_read_secret_arns) > 0 ? 1 : 0

  name   = "${var.project_name}-${var.environment}-ec2-read-secrets"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_read_secrets[0].json
}

resource "aws_iam_role_policy" "ec2_write_secrets" {
  count = length(var.ops_write_secret_arns) > 0 ? 1 : 0

  name   = "${var.project_name}-${var.environment}-ec2-write-secrets"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_write_secrets[0].json
}

resource "aws_iam_instance_profile" "ec2" {
  name = local.ec2_instance_profile_name
  role = aws_iam_role.ec2.name

  tags = merge(local.common_tags, {
    Name = local.ec2_instance_profile_name
  })
}
