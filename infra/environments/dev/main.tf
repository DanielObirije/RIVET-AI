locals {
  prefix = "${var.project_name}-${var.environment}"

  # one ECR repository, one tag namespace per image, so a single registry URL
  # serves all three services without them overwriting each other's latest
  image_tags = {
    web    = "web-${var.image_tag}"
    api    = "api-${var.image_tag}"
    worker = "worker-${var.image_tag}"
  }

  # built from the instance, because the hostname does not exist until apply;
  # urlencode keeps a password containing @ or : from corrupting the URL
  database_url = "postgresql://${module.rds.master_username}:${urlencode(var.db_password)}@${module.rds.instance_address}:${module.rds.instance_port}/${module.rds.database_name}?sslmode=require"

  # the page and its API share the load balancer, so this is both the base URL
  # the browser calls and the origin a presigned S3 upload arrives from
  web_origin = "http://${module.alb.web_alb_dns_name}"

  # the API and worker send OTLP gRPC to the Collector on the ops instance
  otlp_endpoint = "http://${module.ec2.private_ip}:4317"
}

module "networking" {
  source = "../../modules/networking"

  project_name      = var.project_name
  environment       = var.environment
  ssh_allowed_cidr  = var.ssh_allowed_cidr
  warp_source_cidrs = var.warp_source_cidrs
}

module "alb" {
  source = "../../modules/alb"

  project_name           = var.project_name
  environment            = var.environment
  vpc_id                 = module.networking.vpc_id
  web_security_group_id  = module.networking.web_security_group_id
  app_security_group_id  = module.networking.app_security_group_id
  public_subnet_ids      = module.networking.public_subnet_ids
  private_app_subnet_ids = module.networking.private_app_subnet_ids
}

module "storage" {
  source = "../../modules/s3"

  project_name = var.project_name
  environment  = var.environment

  # the browser PUTs presigned uploads straight to S3, so the bucket needs the
  # web origin in its CORS rule or every upload fails preflight
  cors_allowed_origins = [local.web_origin]
}

module "sqs" {
  source = "../../modules/sqs"

  project_name = var.project_name
  environment  = var.environment
}

module "ecs-cluster" {
  source = "../../modules/ecs-cluster"

  project_name = var.project_name
  environment  = var.environment
}

module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
  environment  = var.environment
}

module "rds" {
  source = "../../modules/rds"

  project_name = var.project_name
  environment  = var.environment

  db_subnet_group_name = module.networking.db_subnet_group_name
  db_security_group_id = module.networking.db_security_group_id

  # same password the DATABASE_URL in Secrets Manager carries, so the secret
  # and the instance cannot drift apart
  master_password = var.db_password

  # a dev box does not need a warm standby, and a final snapshot on destroy
  # would only leave an orphan behind
  multi_az            = false
  skip_final_snapshot = true
}

module "asm" {
  source = "../../modules/asm"

  project_name            = var.project_name
  environment             = var.environment
  database_url            = local.database_url
  deepseek_api_key        = var.deepseek_api_key
  langsmith_api_key       = var.langsmith_api_key
  slack_webhook_url       = var.slack_webhook_url
  cloudflare_tunnel_token = var.cloudflare_tunnel_token
  grafana_otlp_auth       = var.grafana_otlp_auth
}

module "iam" {
  source = "../../modules/iam"

  project_name  = var.project_name
  environment   = var.environment
  s3_bucket_arn = module.storage.bucket_arn
  sqs_queue_arn = module.sqs.queue_arn

  # the execution role reads both secrets when the container starts
  secret_arns = [
    module.asm.database_secret_arn,
    module.asm.api_keys_secret_arn,
  ]

  slack_webhook_secret_arn = module.asm.slack_webhook_secret_arn

  ops_read_secret_arns = [
    module.asm.database_secret_arn,
    module.asm.cloudflare_tunnel_secret_arn,
    module.asm.grafana_otlp_auth_secret_arn,
  ]

  ops_write_secret_arns = [
    module.asm.flagsmith_secret_arn,
  ]
}

module "ec2" {
  source = "../../modules/ec2"

  project_name              = var.project_name
  environment               = var.environment
  ops_subnet_id             = module.networking.private_ops_subnet_ids[0]
  ops_security_group_id     = module.networking.ops_security_group_id
  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  instance_type             = var.ops_instance_type
  data_volume_size          = var.ops_data_volume_size

  grafana_otlp_endpoint        = var.grafana_otlp_endpoint
  cloudflare_tunnel_secret_arn = module.asm.cloudflare_tunnel_secret_arn
  grafana_otlp_auth_secret_arn = module.asm.grafana_otlp_auth_secret_arn
  database_secret_arn          = module.asm.database_secret_arn
  flagsmith_secret_arn         = module.asm.flagsmith_secret_arn
}

module "lambda" {
  source = "../../modules/lambda"

  project_name             = var.project_name
  environment              = var.environment
  execution_role_arn       = module.iam.slack_lambda_role_arn
  slack_webhook_secret_arn = module.asm.slack_webhook_secret_arn
}

module "web" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = var.environment
  service_name = "web"

  repository_url = module.ecr.repository_url
  image_tag      = local.image_tags.web
  container_port = 3000

  subnet_ids         = module.networking.private_app_subnet_ids
  security_group_id  = module.networking.app_security_group_id
  execution_role_arn = module.iam.execution_role_arn

  cluster_arn      = module.ecs-cluster.cluster_arn
  target_group_arn = module.alb.web_target_group_arn
  log_group_name   = module.cloudwatch.log_group_name

  # no task_role_arn: the web container never calls AWS
  container_environment = {
    API_BASE_URL       = local.web_origin
    MAX_UPLOAD_SIZE_MB = tostring(var.max_upload_size_mb)
  }
}

module "api" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = var.environment
  service_name = "api"

  repository_url = module.ecr.repository_url
  image_tag      = local.image_tags.api
  container_port = 8000

  subnet_ids         = module.networking.private_app_subnet_ids
  security_group_id  = module.networking.app_security_group_id
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn

  cluster_arn      = module.ecs-cluster.cluster_arn
  target_group_arn = module.alb.app_target_group_arn
  log_group_name   = module.cloudwatch.log_group_name

  container_environment = {
    AWS_REGION                  = var.aws_region
    SQS_QUEUE_URL               = module.sqs.queue_url
    S3_BUCKET_NAME              = module.storage.bucket_id
    CORS_ALLOWED_ORIGINS        = local.web_origin
    MAX_UPLOAD_SIZE_MB          = tostring(var.max_upload_size_mb)
    OTEL_SERVICE_NAME           = "${local.prefix}-api"
    OTEL_EXPORTER_OTLP_ENDPOINT = local.otlp_endpoint
    OTEL_EXPORTER_OTLP_PROTOCOL = "grpc"
    OTEL_TRACES_EXPORTER        = "otlp"
    OTEL_METRICS_EXPORTER       = "otlp"
    OTEL_RESOURCE_ATTRIBUTES    = "deployment.environment=${var.environment}"
  }

  secrets = {
    DATABASE_URL = "${module.asm.database_secret_arn}:DATABASE_URL::"
  }
}

module "worker" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = var.environment
  service_name = "worker"

  repository_url = module.ecr.repository_url
  image_tag      = local.image_tags.worker
  container_port = null

  subnet_ids         = module.networking.private_app_subnet_ids
  security_group_id  = module.networking.app_security_group_id
  execution_role_arn = module.iam.execution_role_arn
  task_role_arn      = module.iam.task_role_arn

  cluster_arn    = module.ecs-cluster.cluster_arn
  log_group_name = module.cloudwatch.log_group_name

  container_environment = {
    AWS_REGION                  = var.aws_region
    SQS_QUEUE_URL               = module.sqs.queue_url
    SQS_VISIBILITY_TIMEOUT      = tostring(module.sqs.visibility_timeout_seconds)
    S3_BUCKET_NAME              = module.storage.bucket_id
    MAX_UPLOAD_SIZE_MB          = tostring(var.max_upload_size_mb)
    OTEL_SERVICE_NAME           = "${local.prefix}-worker"
    OTEL_EXPORTER_OTLP_ENDPOINT = local.otlp_endpoint
    OTEL_EXPORTER_OTLP_PROTOCOL = "grpc"
    OTEL_TRACES_EXPORTER        = "otlp"
    OTEL_METRICS_EXPORTER       = "otlp"
    OTEL_RESOURCE_ATTRIBUTES    = "deployment.environment=${var.environment}"
    LANGSMITH_TRACING           = "true"
    LANGSMITH_ENDPOINT          = "https://api.smith.langchain.com"
    LANGSMITH_PROJECT           = local.prefix
  }

  secrets = {
    DATABASE_URL      = "${module.asm.database_secret_arn}:DATABASE_URL::"
    DEEPSEEK_API_KEY  = "${module.asm.api_keys_secret_arn}:DEEPSEEK_API_KEY::"
    LANGSMITH_API_KEY = "${module.asm.api_keys_secret_arn}:LANGSMITH_API_KEY::"
  }
}

module "sns" {
  source = "../../modules/sns"

  project_name = var.project_name
  environment  = var.environment

  lambda_function_arn  = module.lambda.function_arn
  lambda_function_name = module.lambda.function_name
}

module "cloudwatch" {
  source = "../../modules/cloudwatch"

  project_name      = var.project_name
  environment       = var.environment
  retention_in_days = var.retention_in_days

  sns_topic_arn     = module.sns.topic_arn
  ecs_cluster_name  = module.ecs-cluster.cluster_name
  ecs_service_names = [module.web.service_name, module.api.service_name, module.worker.service_name]

  web_alb_arn_suffix          = module.alb.web_alb_arn_suffix
  web_target_group_arn_suffix = module.alb.web_target_group_arn_suffix
  app_target_group_arn_suffix = module.alb.app_target_group_arn_suffix

  rds_instance_identifier = module.rds.instance_identifier
  jobs_queue_name         = module.sqs.queue_name
  dlq_queue_name          = module.sqs.dlq_name
  ec2_instance_id         = module.ec2.instance_id

  lambda_function_name = module.lambda.function_name
}
