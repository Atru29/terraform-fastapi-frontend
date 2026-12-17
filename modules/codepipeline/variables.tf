variable "name" {
  description = "Prefijo de nombres"
  type        = string
}

variable "github_repository" {
  description = "Repositorio del frontend (owner/repo)"
  type        = string
}

variable "branch" {
  description = "Rama que dispara el pipeline"
  type        = string
  default     = "main"
}

variable "site_bucket_name" {
  description = "Bucket S3 del sitio (destino del Deploy)"
  type        = string
}

variable "site_bucket_arn" {
  type = string
}

variable "api_base_url" {
  description = "Base de la API para el build de React"
  type        = string
  default     = "/api"
}
