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
  value = try(module.github_oidc[0].role_arn, null)
}

output "pipeline_name" {
  value = module.codepipeline.pipeline_name
}

output "github_connection_arn" {
  value = module.codepipeline.connection_arn
}

output "github_connection_status" {
  value = module.codepipeline.connection_status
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
