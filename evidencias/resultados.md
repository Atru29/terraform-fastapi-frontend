# Resultados · React en S3 + CloudFront, FastAPI en ECS

Ejecutado el 2026-12-15 (UTC) en `us-east-1`. ID de cuenta enmascarado (`9560****7678`).

Sitio: https://d17g0urn6ipoav.cloudfront.net

## 1. Infraestructura con Terraform

```text
Plan: 37 to add, 0 to change, 0 to destroy.
ECR + imagen: 1 added · resto: 36 added
$ terraform plan
No changes. Your infrastructure matches the configuration.
```

Módulos: `vpc` (externo), `ecr`, `ecs`, `alb`, `frontend` (S3 + CloudFront + OAC) y `github_oidc` (IAM).

## 2. S3 privado

```text
BlockPublicAcls / IgnorePublicAcls / BlockPublicPolicy / RestrictPublicBuckets = true
GET directo al objeto en S3  -> 403
```

Política del bucket: solo `cloudfront.amazonaws.com` puede `s3:GetObject`, y solo si la petición viene de la distribución `E2AG4PRK18MAU` (`AWS:SourceArn`, OAC).

## 3. Build publicado por el pipeline

```text
index.html, favicon.svg
assets/index-MZ8XgIOK.js (238.9 KiB), assets/index-NGms3M-_.css, fuentes .woff2
```

## 4. CloudFront

```text
GET https://d17g0urn6ipoav.cloudfront.net/            -> 200
GET http://d17g0urn6ipoav.cloudfront.net/             -> 301 (redirige a HTTPS)
GET https://d17g0urn6ipoav.cloudfront.net/api/health  -> {"status":"ok",...}
Invalidación I13EMO13JKUG5L6U6YOVHNRMR5 -> Completed (02:27:26 UTC)
```

## 5. La API solo es accesible vía CloudFront

```text
GET http://<ALB>/health (directo) -> sin conexión (timeout): el SG solo admite CloudFront
```

## 6. CI/CD con OIDC (sin access keys)

El workflow `deploy-aws.yml` del repo del frontend asume el rol `fastapi-github-deploy` con un token OIDC.
La condición exige:

```text
aud = sts.amazonaws.com
sub = repo:Atru29@83994039/Front_end_example@1412694109:ref:refs/heads/main
```

Permisos del rol: `s3:ListBucket` y `s3:PutObject/DeleteObject` sobre el bucket del sitio, y
`cloudfront:CreateInvalidation/GetInvalidation` sobre la distribución.

### Problema encontrado

Las dos primeras ejecuciones fallaron con `Not authorized to perform sts:AssumeRoleWithWebIdentity`.
CloudTrail mostró que GitHub envía el `sub` con los IDs numéricos del dueño y del repositorio
(`repo:owner@ID/repo@ID:ref:...`). Se corrigió la condición de confianza en Terraform.

## Limpieza

```bash
terraform destroy
```
