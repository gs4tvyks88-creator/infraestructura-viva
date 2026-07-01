# Infraestructura Viva — Migración on-premise a AWS

Proyecto final del **Módulo 4 — Fundamentos de Tecnología Cloud** (Bootcamp de Arquitectura Cloud · Alkemy).

Propuesta de arquitectura para migrar el entorno on-premise de **Soluciones Digitales ACME** (áreas de ventas, soporte y finanzas) a la nube de **AWS**, cubriendo seis capas: cómputo, bases de datos, almacenamiento, red, monitoreo y mensajería. Todo el diseño se basa en los manuales del módulo y es reproducible con **AWS Free Tier**, **AWS Academy** y **SQLiteOnline**.

---

## Arquitectura en una vista

![Arquitectura general](docs/diagramas/01_general.png)

- **Edge / CDN:** Route 53 + CloudFront (SSL/TLS) sirviendo el sitio estático desde S3.
- **Red:** VPC `10.0.0.0/16` con subredes públicas y privadas en 2 zonas de disponibilidad (us-east-1).
- **Cómputo:** EC2 + Auto Scaling detrás de un Application Load Balancer.
- **Datos:** Amazon RDS (MySQL, Multi-AZ) + Amazon DynamoDB (NoSQL con GSI).
- **Almacenamiento:** S3 + ciclo de vida a Glacier / Deep Archive.
- **Mensajería:** SNS + SQS con Dead Letter Queue y política de reintentos.
- **Observabilidad:** CloudWatch (métricas, logs, alarmas) con notificación SNS y remediación automática.

---

## Estructura del repositorio

```
infraestructura-viva/
├── docs/                 # Documento de arquitectura, informe resumido y diagramas
│   ├── Infraestructura_Viva_Arquitectura.docx
│   ├── Infraestructura_Viva_Resumen.docx
│   └── diagramas/        # 01_general, 02_network, 03_observability, 04_lifecycle (.png)
├── infra/                # Scripts y políticas de infraestructura
│   ├── user-data.sh      # Arranque de la EC2 (Amazon Linux 2023, dnf)
│   ├── s3-lifecycle.json # Política de ciclo de vida del bucket de archivado
│   └── sqs-redrive.json  # Política de reintentos (DLQ, maxReceiveCount=5)
├── sql/                  # Esquema y consultas (probadas en SQLiteOnline)
│   └── esquema_y_consultas.sql
└── app/                  # Aplicación de ejemplo (web + integración con datos)
```

---

## Decisiones clave (resumen)

| Capa | Servicio | Por qué (alternativa descartada) |
|------|----------|----------------------------------|
| Cómputo | EC2 + Auto Scaling | Migración directa con control del SO; carga 24/7 (Lambda/ECS a futuro) |
| BD relacional | RDS MySQL Multi-AZ | Gestionado, Free Tier y alta disponibilidad (Aurora si se requiere alto rendimiento) |
| BD NoSQL | DynamoDB | Esquema flexible y serverless para tickets de soporte (DocumentDB/Neptune resuelven otros problemas) |
| Almacenamiento | S3 + Glacier | Diferencia uso frecuente y archivado; reduce costo sin gestión manual |
| Red | VPC + SG + NACL + ALB + VPN | Aísla datos y expone solo la web; defensa en profundidad |
| Hosting/CDN | S3 + CloudFront | Latencia global y seguridad; complementa la VPC (en vez de Lightsail) |
| Mensajería | SNS + SQS + DLQ | Desacopla servicios y alertas; resiliencia con reintentos |
| Monitoreo | CloudWatch + SNS | Integración total con AWS; alarmas con acción automática |

---

## Pasos de implementación

1. Crear la VPC, subredes (2 AZ), IGW, NAT, tablas de ruta y Security Groups.
2. Desplegar RDS MySQL (db.t3.micro, Multi-AZ, backups) en subredes privadas de datos.
3. Lanzar EC2 (Amazon Linux 2023) con `infra/user-data.sh`, registrarlas en el Auto Scaling Group tras el ALB.
4. Crear la tabla DynamoDB `TicketsSoporte` con su GSI y habilitar Point-in-Time Recovery.
5. Configurar buckets S3, `infra/s3-lifecycle.json` y la distribución de CloudFront con certificado SSL.
6. Crear tópicos SNS y colas SQS con `infra/sqs-redrive.json` (DLQ + reintentos).
7. Definir métricas, alarmas y acción automática en CloudWatch; validar con una prueba de carga.

> **Costos / limpieza:** la mayoría de los recursos quedan dentro del Free Tier. El **NAT Gateway es facturable**: apagar al terminar la práctica en este orden — NAT Gateway → Elastic IP → instancias → bases de datos.

---

## Pruebas SQL (SQLiteOnline)

El esquema relacional (`usuarios`, `productos`, `pedidos`) y cinco consultas (altas, JOIN, agregación, filtro de stock y rango de fechas) se encuentran en [`sql/esquema_y_consultas.sql`](sql/esquema_y_consultas.sql), validados en SQLiteOnline antes de aplicarlos en Amazon RDS.

---

## Estado de implementación (diseño vs. evidencia)

Este repositorio documenta una **propuesta de arquitectura**; el cuerpo del documento describe el diseño objetivo (producción) y el Anexo F del informe aporta la evidencia real obtenida con herramientas gratuitas. La mayoría de los componentes se implementaron tal como se diseñaron. Tres elementos se evidenciaron con un alcance acotado por el entorno gratuito, documentado de forma transparente:

- **RDS Multi-AZ** → se evidenció en **single-AZ con backups automáticos** (Multi-AZ no disponible en el laboratorio gratuito).
- **EC2 + Auto Scaling** → el cómputo se evidenció con **AWS Lambda** (serverless, opción mínima que admite la consigna) y su prueba de escalabilidad; la VPC y el ALB quedaron creados y activos.
- **CloudFront + SSL** → el sitio se publicó por **alojamiento web de S3**; la distribución CloudFront con OAC y SSL quedó **configurada** pero su creación requirió una verificación de cuenta no disponible en el entorno.

La validación de servicios (S3, RDS, DynamoDB, Lambda, SNS/SQS, CloudWatch) se realizó en un entorno local reproducible con **floci** (emulador de AWS de código abierto, compatible a nivel de API); la red se implementó en la consola de AWS y las consultas SQL en SQLiteOnline.

---

## Reflexión

El mayor desafío fue equilibrar **seguridad, costo y simplicidad**. El aprendizaje central: una buena arquitectura no es la que usa más servicios, sino la que asigna a cada problema el servicio correcto y justifica por qué descarta las alternativas. Diferenciar IaaS, DBaaS, FaaS y SaaS, y razonar el ciclo de vida del almacenamiento por frecuencia de acceso, fueron los conceptos que más ordenaron el diseño.

---

## Herramientas

AWS (EC2, RDS, DynamoDB, S3, VPC, SNS, SQS, CloudFront, CloudWatch) · AWS Academy Learner Lab · Visual Studio Code · SQLiteOnline.

**Autora:** Bárbara Hurtado Ahumada · **Región de referencia:** AWS us-east-1 (Norte de Virginia)
