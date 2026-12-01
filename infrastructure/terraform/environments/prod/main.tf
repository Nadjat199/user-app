module "vpc" {
  source = "../../modules/vpc"

  project_name = var.project_name
  environment  = var.environment
  vpc_cidr     = var.vpc_cidr
}
module "ecr" {
  source = "../../modules/ecr"

  project_name = var.project_name
  environment  = var.environment

  repositories = [
    "frontend",
    "backend"
  ]
}
module "eks" {
  source = "../../modules/eks"

  project_name = var.project_name
  environment  = var.environment

  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_version = "1.35"
  instance_types  = ["t3.medium"]

  desired_size = 2
  min_size     = 2
  max_size     = 4
}
module "rds" {
  source = "../../modules/rds"

  project_name = var.project_name
  environment  = var.environment

  vpc_id = module.vpc.vpc_id

  database_subnet_ids = module.vpc.database_subnet_ids

  eks_security_group_id = module.eks.cluster_security_group_id

  db_name           = "userapp"
  db_username       = "userapp_admin"
  instance_class    = "db.t4g.micro"
  allocated_storage = 20
  multi_az          = false
}
module "iam" {
  source = "../../modules/iam"

  project_name = var.project_name
  environment  = var.environment

  github_owner      = var.github_owner
  github_repository = var.github_repository
  github_branch     = "main"

  ecr_repository_arns = values(module.ecr.repository_arns)

  eks_cluster_name = module.eks.cluster_name
  eks_cluster_arn  = module.eks.cluster_arn

  existing_oidc_provider_arn = var.existing_oidc_provider_arn
}
