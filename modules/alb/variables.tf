variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  description = "CIDR de la VPC (destino del tráfico hacia las tareas)"
  type        = string
}

variable "subnet_ids" {
  description = "Subredes públicas (mínimo 2 AZ)"
  type        = list(string)
}

variable "target_port" {
  type    = number
  default = 8000
}

variable "health_check_path" {
  type    = string
  default = "/health"
}
