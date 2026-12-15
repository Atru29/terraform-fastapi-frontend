variable "name" {
  description = "Prefijo de nombres"
  type        = string
}

variable "enable_api_origin" {
  description = "Enrutar /api/* a la API"
  type        = bool
  default     = false
}

variable "api_origin_domain" {
  description = "DNS del origen de la API para /api/* (null = solo sitio estático)"
  type        = string
  default     = null
}
