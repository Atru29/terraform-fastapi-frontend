output "pipeline_name" {
  value = aws_codepipeline.frontend.name
}

output "connection_arn" {
  value = aws_codestarconnections_connection.github.arn
}

output "connection_status" {
  value = aws_codestarconnections_connection.github.connection_status
}

output "codebuild_project" {
  value = aws_codebuild_project.build.name
}
