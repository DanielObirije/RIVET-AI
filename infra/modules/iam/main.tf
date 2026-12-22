locals {
  role_name                 = "${var.project_name}-${var.environment}-ecs-execution-role"
  task_role_name            = "${var.project_name}-${var.environment}-ecs-task-role"
  slack_lambda_role_name    = "${var.project_name}-${var.environment}-slack-alert-lambda-role"
  ec2_role_name             = "${var.project_name}-${var.environment}-ec2-role"
  ec2_instance_profile_name = "${var.project_name}-${var.environment}-ec2-profile"
  execution_policy_arn      = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  lambda_logs_policy_arn    = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
  ec2_ssm_policy_arn        = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
