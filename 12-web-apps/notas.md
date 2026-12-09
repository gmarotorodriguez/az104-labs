# Lab 12 – Implement Web Apps (AZ-104 Lab 09a oficial)

**Escenario:** migrar webs PHP a Azure App Service, probar cambios en una ranura de staging, pasarlos a producción con un swap y configurar el escalado automático.

**Región:** `spaincentral`. **Plan:** Premium v3 **P0v3** (Linux). **Coste:** céntimos (se borró al terminar).

## Qué se ha hecho

| Tarea | Qué | Dónde en el portal |
|---|---|---|
| 1 | Web App PHP 8.5 en **Linux** sobre un plan **Premium v3** | App Services → Create → Web App |
| 2 | Ranura de implementación **staging** (*Do not clone settings*) | Deployment → Deployment slots → Add slot |
| 3 | En staging: activar **SCM Basic Auth** y desplegar desde **External Git** (`Azure-Samples/php-docs-hello-world`, rama `master`, despliegue manual) | Configuration → General settings; Deployment Center → Settings |
| 4 | **Swap** staging ↔ production: producción pasa a mostrar "Hello World!" | Deployment slots → Swap |
| 5 | **Escalado automático**: escalado elástico en el plan (máx. 2) y mínimo 1 instancia en staging | Cloud Shell + Scale out (App Service plan) → Automatic |

## Incidencias y soluciones

- **Cuota:** el plan P1v3 falló al crear (cuota de la suscripción de estudiante); se creó con **P0v3**, que tiene las mismas funciones.
- **Escenario desactualizado:** el enunciado habla de PHP en Windows, pero App Service ya solo admite PHP en **Linux**.
- **Prueba de carga** (Azure Load Testing) omitida por coste; el escalado se configuró igualmente.

## Conceptos

### App Service plan vs Web App
- **Plan** = las máquinas (CPU, RAM, sistema operativo, región, precio). Se paga el plan, no cada app.
- **Web App** = la aplicación que corre encima. Varias apps pueden compartir un mismo plan.

### Planes y funciones

| Plan | Ranuras | Escalado |
|---|---|---|
| Free / Shared | No | No |
| Basic | No | Manual (hasta 3 instancias) |
| **Standard** | **5** | Automático por reglas (hasta 10) |
| **Premium v3** | **20** | Por reglas y *Automatic scaling* (hasta 30) |

- *Scale up* = subir de plan (máquinas más potentes). *Scale out* = más instancias.
- Ranuras o autoescalado en un plan Free/Basic → primero hay que subir a Standard.

### Ranuras de implementación (deployment slots)
- Cada ranura es una app en vivo con su propia URL (`<app>-<ranura>.azurewebsites.net`), en el mismo plan.
- **Swap:** Azure calienta la ranura de origen y luego intercambia el enrutamiento → sin corte. Intercambia, no copia: si algo falla, otro swap revierte.
- **Deployment slot setting (sticky):** la configuración marcada así no viaja con el swap (por ejemplo, la cadena de conexión a la base de datos de pruebas).
- **Traffic %:** enviar un porcentaje de usuarios reales a otra ranura (despliegue canario).
- Uso típico de varias ranuras: dev, qa, staging, hotfix, una por funcionalidad.

### Despliegue
- **Continuo (CI/CD):** cada cambio en la rama elegida se despliega solo (GitHub Actions, Azure Repos…).
- **Manual (push):** se despliega cuando uno quiere (External Git, ZIP, FTP).
- **SCM / Kudu:** el motor de despliegue de App Service. Su autenticación básica (usuario y contraseña) se deja desactivada en producción y se despliega con identidades (no hay contraseñas que filtrar, se sabe quién despliega, aplica MFA).

### Escalado
| | Automatic | Rules based |
|---|---|---|
| Decide | Azure, según el tráfico HTTP | Reglas propias (CPU, memoria, cola, horario…) |
| Plan mínimo | Premium v2/v3 | Standard |
| Se configura | Ráfaga máxima, instancias siempre preparadas | Mínimo/máximo/por defecto, reglas de subida **y** de bajada, cooldown |

- Con reglas, siempre una regla para escalar hacia fuera y otra para volver hacia dentro.
- Al activar el escalado elástico por CLI, primero se actualiza el **plan** y después la **app**.
