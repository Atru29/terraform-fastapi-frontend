variable "repository_name" {
  description = "Nombre del repositorio ECR"
  type        = string
}

variable "force_delete" {
  description = "Permite borrar el repositorio aunque tenga imágenes"
  type        = bool
  default     = true
}
