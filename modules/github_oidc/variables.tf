variable "name" {
  type = string
}

variable "github_repository" {
  description = "Repositorio autorizado, formato owner/repo"
  type        = string

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "Usa el formato owner/repo."
  }
}

variable "github_branches" {
  description = "Ramas que pueden asumir el rol"
  type        = list(string)
  default     = ["main"]
}

variable "create_oidc_provider" {
  description = "false si la cuenta ya tiene el proveedor OIDC de GitHub"
  type        = bool
  default     = true
}

variable "bucket_arn" {
  type = string
}

variable "distribution_arn" {
  type = string
}

variable "github_owner_id" {
  description = "ID numérico del dueño (solo si GitHub envía el sub con IDs)"
  type        = number
  default     = null
}

variable "github_repository_id" {
  description = "ID numérico del repositorio (solo si GitHub envía el sub con IDs)"
  type        = number
  default     = null
}
