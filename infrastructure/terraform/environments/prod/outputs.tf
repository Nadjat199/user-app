output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "database_subnet_ids" {
  value = module.vpc.database_subnet_ids
}
output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "ecr_repository_arns" {
  value = module.ecr.repository_arns
}
output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_cluster_security_group_id" {
  value = module.eks.cluster_security_group_id
}
output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "rds_jdbc_url" {
  value = module.rds.jdbc_url
}

output "rds_secret_arn" {
  value = module.rds.db_secret_arn
}

output "rds_security_group_id" {
  value = module.rds.db_security_group_id
}
output "github_actions_role_arn" {
  value = module.iam.github_actions_role_arn
}

output "github_oidc_provider_arn" {
  value = module.iam.oidc_provider_arn
}
