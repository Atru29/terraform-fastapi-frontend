# ---------------------------------------------------------------------------
# Módulo ECS (Fargate): 1 cluster, 1 task definition, 1 servicio,
# 1 security group y 1 task execution role. Se registra en un ALB si se le pasa
# un target group.
# ---------------------------------------------------------------------------

resource "aws_ecs_cluster" "this" {
  name = "${var.name}-cluster"
}

resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.name}"
  retention_in_days = var.log_retention_days
}

# Task Execution Role: permite a ECS descargar la imagen de ECR y escribir logs.
data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "execution" {
  name               = "${var.name}-task-execution-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# Security Group de las tareas: puerto de la app solo desde IPs autorizadas.
resource "aws_security_group" "tasks" {
  name_prefix = "${var.name}-tasks-"
  description = "Tareas ECS de ${var.name}"
  vpc_id      = var.vpc_id

  egress {
    description = "Salida a ECR, CloudWatch e Internet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Acceso directo opcional (pruebas) desde IPs autorizadas.
resource "aws_vpc_security_group_ingress_rule" "app" {
  for_each = toset(var.allowed_cidrs)

  security_group_id = aws_security_group.tasks.id
  description       = "FastAPI desde IP autorizada"
  ip_protocol       = "tcp"
  from_port         = var.container_port
  to_port           = var.container_port
  cidr_ipv4         = each.value
}

# Tráfico desde el balanceador (si el módulo recibe su Security Group).
resource "aws_vpc_security_group_ingress_rule" "from_lb" {
  count = var.attach_to_lb ? 1 : 0

  security_group_id            = aws_security_group.tasks.id
  description                  = "FastAPI desde el ALB"
  ip_protocol                  = "tcp"
  from_port                    = var.container_port
  to_port                      = var.container_port
  referenced_security_group_id = var.lb_security_group_id
}

locals {
  log_options = {
    awslogs-group  = aws_cloudwatch_log_group.this.name
    awslogs-region = var.aws_region
  }
}

# Fargate usa red awsvpc: los contenedores de la tarea comparten "localhost".
# La API ejecuta init_db() al arrancar, así que PostgreSQL y Redis viajan como
# contenedores auxiliares dentro de la misma tarea (no se exponen en el SG).
resource "aws_ecs_task_definition" "this" {
  family                   = var.name
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name              = "fastapi"
      image             = var.container_image
      essential         = true
      memoryReservation = 192
      portMappings = [{
        containerPort = var.container_port
        protocol      = "tcp"
      }]
      environment = [
        { name = "DATABASE_URL", value = "postgresql://app:app@localhost:5432/users" },
        { name = "REDIS_URL", value = "redis://localhost:6379/0" },
      ]
      dependsOn = [
        { containerName = "postgres", condition = "HEALTHY" },
        { containerName = "redis", condition = "START" },
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options   = merge(local.log_options, { awslogs-stream-prefix = "fastapi" })
      }
    },
    {
      name              = "postgres"
      image             = "public.ecr.aws/docker/library/postgres:17-alpine"
      essential         = true
      memoryReservation = 192
      environment = [
        { name = "POSTGRES_USER", value = "app" },
        { name = "POSTGRES_PASSWORD", value = "app" }, # solo laboratorio: puerto no expuesto
        { name = "POSTGRES_DB", value = "users" },
      ]
      healthCheck = {
        command     = ["CMD-SHELL", "pg_isready -U app -d users"]
        interval    = 5
        timeout     = 3
        retries     = 10
        startPeriod = 10
      }
      logConfiguration = {
        logDriver = "awslogs"
        options   = merge(local.log_options, { awslogs-stream-prefix = "postgres" })
      }
    },
    {
      name              = "redis"
      image             = "public.ecr.aws/docker/library/redis:7.4-alpine"
      essential         = true
      memoryReservation = 64
    },
  ])
}

resource "aws_ecs_service" "this" {
  name            = "${var.name}-service"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [aws_security_group.tasks.id]
    assign_public_ip = true # subredes públicas sin NAT: la IP pública permite descargar la imagen
  }

  # Registro opcional en un target group (ALB).
  dynamic "load_balancer" {
    for_each = var.attach_to_lb ? [1] : []
    content {
      target_group_arn = var.target_group_arn
      container_name   = "fastapi"
      container_port   = var.container_port
    }
  }

  health_check_grace_period_seconds = var.attach_to_lb ? 60 : null

  depends_on = [aws_iam_role_policy_attachment.execution]
}
