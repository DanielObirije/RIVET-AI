data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "slack_lambda_secrets" {
  statement {
    sid       = "ReadSlackWebhook"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.slack_webhook_secret_arn]
  }
}

resource "aws_iam_role" "slack_lambda" {
  name               = local.slack_lambda_role_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json

  tags = merge(local.common_tags, {
    Name = local.slack_lambda_role_name
  })
}

resource "aws_iam_role_policy_attachment" "slack_lambda_logs" {
  role       = aws_iam_role.slack_lambda.name
  policy_arn = local.lambda_logs_policy_arn
}

resource "aws_iam_role_policy" "slack_lambda_secrets" {
  name   = "${var.project_name}-${var.environment}-slack-alert-lambda-secrets"
  role   = aws_iam_role.slack_lambda.id
  policy = data.aws_iam_policy_document.slack_lambda_secrets.json
}
