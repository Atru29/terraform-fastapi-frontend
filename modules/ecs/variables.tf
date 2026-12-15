variable "name" {
  description = "Prefijo de nombres de los recursos"
  type        = string
}

variable "aws_region" {
  description = "Región (para los logs de CloudWatch)"
  type        = string
}

variable "vpc_id" {
  description = "VPC de las tareas (output del módulo VPC)"
  type        = string
}

variable "subnet_ids" {
  description = "Subredes públicas de las tareas (output del módulo VPC)"
  type        = list(string)
}

variable "container_image" {
  description = "Imagen completa con tag (output del módulo ECR + tag)"
  type        = string
}

variable "container_port" {
  type    = number
  default = 8000
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "desired_count" {
  type    = number
  default = 1
}

variable "allowed_cidrs" {
  description = "CIDRs autorizados a llegar directo al puerto de la app (pruebas)"
  type        = list(string)
  default     = []
}

variable "attach_to_lb" {
  description = "Registrar las tareas en un ALB (requiere target_group_arn y lb_security_group_id)"
  type        = bool
  default     = false
}

variable "target_group_arn" {
  description = "Target group del ALB donde registrar las tareas (null = sin ALB)"
  type        = string
  default     = null
}

variable "lb_security_group_id" {
  description = "Security Group del ALB autorizado a llegar al puerto de la app"
  type        = string
  default     = null
}

variable "log_retention_days" {
  type    = number
  default = 1
}
