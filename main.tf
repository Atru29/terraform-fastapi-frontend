data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)
}

# ---------------------------------------------------------------------------
# Base existente (laboratorio de módulos): VPC externo + ECR + ECS
# ---------------------------------------------------------------------------

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "${var.project}-vpc"
  cidr = var.vpc_cidr

  azs             = local.azs
  public_subnets  = var.public_subnet_cidrs
  private_subnets = []

  enable_nat_gateway      = false
  map_public_ip_on_launch = true
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = var.repository_name
}

module "ecs" {
  source = "./modules/ecs"

  name            = var.project
  aws_region      = var.aws_region
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.public_subnets
  container_image = "${module.ecr.repository_url}:${var.image_tag}"
  container_port  = var.container_port
  cpu             = var.task_cpu
  memory          = var.task_memory
  desired_count   = var.desired_count
  allowed_cidrs   = var.allowed_cidrs

  # Extensión: la API se publica detrás del ALB.
  attach_to_lb         = true
  target_group_arn     = module.alb.target_group_arn
  lb_security_group_id = module.alb.security_group_id
}

# ---------------------------------------------------------------------------
# Extensión: frontend React
# ---------------------------------------------------------------------------

# Origen estable para la API (solo acepta tráfico de CloudFront).
module "alb" {
  source = "./modules/alb"

  name        = var.project
  vpc_id      = module.vpc.vpc_id
  vpc_cidr    = var.vpc_cidr
  subnet_ids  = module.vpc.public_subnets
  target_port = var.container_port
}

# S3 privado + CloudFront + OAC; /api/* -> ALB.
module "frontend" {
  source = "./modules/frontend"

  name              = var.project
  enable_api_origin = true
  api_origin_domain = module.alb.dns_name
}

# AWS controla el pipeline: CodeConnections -> CodePipeline V2 -> CodeBuild -> S3.
module "codepipeline" {
  source = "./modules/codepipeline"

  name              = var.project
  github_repository = var.frontend_repository
  branch            = var.frontend_branches[0]
  site_bucket_name  = module.frontend.bucket_name
  site_bucket_arn   = module.frontend.bucket_arn
}

# Alternativa del laboratorio anterior (GitHub Actions + OIDC). Desactivada por defecto.
module "github_oidc" {
  count  = var.enable_github_actions ? 1 : 0
  source = "./modules/github_oidc"

  name                 = var.project
  github_repository    = var.frontend_repository
  github_branches      = var.frontend_branches
  github_owner_id      = var.frontend_owner_id
  github_repository_id = var.frontend_repository_id
  create_oidc_provider = var.create_oidc_provider
  bucket_arn           = module.frontend.bucket_arn
  distribution_arn     = module.frontend.distribution_arn
}
