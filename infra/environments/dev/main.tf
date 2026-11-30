module "networking" {
  source = "../../modules/networking"

  project_name     = var.project_name
  environment      = var.environment
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

module "load_balancing" {
  source = "../../modules/load-balancing"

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
}
 