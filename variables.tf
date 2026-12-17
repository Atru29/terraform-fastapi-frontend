variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Prefijo de nombres"
  type        = string
  default     = "fastapi"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "az_count" {
  type    = number
  default = 2
}

variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "repository_name" {
  type    = string
  default = "fastapi"
}

variable "image_tag" {
  type    = string
  default = "prod"
}

variable "container_port" {
  type    = number
  default = 8000
}

variable "task_cpu" {
  type    = number
  default = 256
}

variable "task_memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "allowed_cidrs" {
  description = "IPs con acceso directo al puerto 8000 de la tarea (pruebas). Vacío = solo vía CloudFront"
  type        = list(string)
  default     = []
}

variable "frontend_repository" {
  description = "Repositorio de GitHub del frontend React (owner/repo)"
  type        = string
}

variable "frontend_branches" {
  description = "Ramas del frontend autorizadas a desplegar"
  type        = list(string)
  default     = ["main"]
}

variable "create_oidc_provider" {
  description = "false si la cuenta ya tiene el proveedor OIDC de GitHub"
  type        = bool
  default     = true
}

variable "frontend_owner_id" {
  description = "ID numérico del dueño del repo en GitHub (claim sub con IDs)"
  type        = number
  default     = null
}

variable "frontend_repository_id" {
  description = "ID numérico del repo en GitHub (claim sub con IDs)"
  type        = number
  default     = null
}

variable "enable_github_actions" {
  description = "Crear también el rol OIDC para GitHub Actions (laboratorio anterior)"
  type        = bool
  default     = false
}
