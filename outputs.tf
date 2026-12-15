output "frontend_url" {
  value = "https://${module.frontend.domain_name}"
}

output "s3_bucket" {
  value = module.frontend.bucket_name
}

output "cloudfront_distribution_id" {
  value = module.frontend.distribution_id
}

output "github_actions_role_arn" {
  value = module.github_oidc.role_arn
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "cluster_name" {
  value = module.ecs.cluster_name
}

output "service_name" {
  value = module.ecs.service_name
}

output "alb_dns_name" {
  value = module.alb.dns_name
}
