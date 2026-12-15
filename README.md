# Infraestructura FastAPI + React (Terraform)

Extiende la infraestructura de ECS con módulos (VPC, ECR, ECS) con el hosting del frontend: **S3 privado + CloudFront + OAC** e **IAM con OIDC** para que GitHub Actions despliegue sin access keys.

> La infraestructura crea los recursos; el pipeline del frontend despliega el software.

```text
Navegador ──HTTPS──► CloudFront ──(OAC, firmado)──► S3 privado (build de React)
                        │
                        └─ /api/* ──HTTP──► ALB (solo CloudFront) ──► ECS Fargate (FastAPI)

GitHub Actions (repo React) ──OIDC──► rol IAM ──► s3 sync + create-invalidation
```

| Módulo | Tipo | Contenido |
| --- | --- | --- |
| `vpc` | externo (Registry, `~> 6.0`) | VPC, 2 subredes públicas, IGW |
| `modules/ecr` | propio | Repositorio de la imagen de FastAPI |
| `modules/ecs` | propio | Cluster, task definition Fargate, servicio, SG, execution role |
| `modules/alb` | propio | ALB, target group y listener. Ingreso solo desde la lista administrada de CloudFront |
| `modules/frontend` | propio | S3 privado, OAC, CloudFront (sitio + `/api/*`), política del bucket |
| `modules/github_oidc` | propio | Proveedor OIDC de GitHub y rol de despliegue con permisos mínimos |

**Por qué hay un ALB:** CloudFront necesita un origen con nombre DNS estable, y la IP de una tarea Fargate cambia. Además, la página es HTTPS y el navegador bloquearía llamadas HTTP directas a la API.

## Cumplimiento del laboratorio

Sitio: https://d17g0urn6ipoav.cloudfront.net · Frontend: https://github.com/Atru29/Front_end_example · Salidas reales: [evidencias/resultados.md](evidencias/resultados.md)

| Requisito | Dónde se cumple | Evidencia |
| --- | --- | --- |
| Repositorio Terraform separado | Este repositorio | — |
| Extender VPC existente | [`main.tf`](main.tf), módulo externo `terraform-aws-modules/vpc/aws` | ALB y tareas en sus subredes |
| Extender ECR existente | [`modules/ecr`](modules/ecr/main.tf) | Imagen `fastapi:prod` |
| Extender ECS existente | [`modules/ecs`](modules/ecs/main.tf): se añade el registro en el ALB | `/api/health` → 200 |
| S3 privado | [`modules/frontend`](modules/frontend/main.tf): bloqueo de acceso público y cifrado | GET directo a S3 → 403 |
| CloudFront | [`modules/frontend`](modules/frontend/main.tf): sitio y `/api/*` | `/` → 200, HTTP → 301 |
| OAC | `aws_cloudfront_origin_access_control` + política con `AWS:SourceArn` | Solo esta distribución lee el bucket |
| IAM | [`modules/github_oidc`](modules/github_oidc/main.tf): proveedor OIDC y rol de mínimo privilegio | Trust limitado al repo y a `main` |
| La infraestructura crea recursos; el pipeline despliega | Terraform no sube el build; lo hace GitHub Actions del frontend | Workflow en verde e invalidación `Completed` |

## Uso

```bash
aws login --region us-east-1
eval "$(aws configure export-credentials --format env)"
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform validate
terraform apply -target=module.ecr   # repositorio
scripts/push-image.sh                # imagen
terraform apply                      # resto
terraform output
```

Después, en el repo del frontend (**Settings → Secrets and variables → Actions → Variables**):

| Variable | Valor (`terraform output`) |
| --- | --- |
| `AWS_ROLE_ARN` | `github_actions_role_arn` |
| `AWS_REGION` | `us-east-1` |
| `S3_BUCKET` | `s3_bucket` |
| `CLOUDFRONT_DISTRIBUTION_ID` | `cloudfront_distribution_id` |

## Limpieza

```bash
terraform destroy
```
