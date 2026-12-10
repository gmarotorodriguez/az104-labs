# Lab 13 – Implement Azure Container Instances (AZ-104 Lab 09b oficial)

**Escenario:** una web que corre en una VM local se quiere llevar a la nube sin administrar servidores; se evalúa Azure Container Instances (ACI) con una imagen Docker.

**Región:** `spaincentral`. **Tamaño:** 1 vCPU, 1,5 GiB (Linux). **Coste:** céntimos (se borró al terminar).

## Qué se ha hecho

| Tarea | Qué | Dónde en el portal |
|---|---|---|
| 1 | Contenedor `az104-c1` con la imagen de inicio rápido `mcr.microsoft.com/azuredocs/aci-helloworld:latest` (Linux) | Container instances → Create |
| 1 | Red pública, puerto 80 y **DNS name label** único | Networking |
| 1 | **Enable container instance logs** desmarcado (no crea Log Analytics) | Monitoring |
| 2 | Estado **Running** y web "Welcome to Azure Container Instances" desde el FQDN | Overview |
| 2 | Logs del contenedor con las peticiones `GET /` del navegador | Settings → Containers → Logs |

## Observaciones

- **DNS name label scope reuse = Tenant:** Azure añade un hash a la etiqueta (`<etiqueta>.<hash>.<región>.azurecontainer.io`) para que nadie de otro tenant pueda reutilizarla si se borra el contenedor. Con *Unsecure* queda `<etiqueta>.<región>.azurecontainer.io`.
- La web se sirve por **HTTP** (sin certificado).
- En los logs, la primera petición devuelve **200** y las recargas **304** (*Not Modified*, el navegador usa su caché); `favicon.ico` devuelve **404** porque la app no tiene icono.
- El aviso del portal sobre el límite de descargas de **Docker Hub** no afecta: la imagen viene de **MCR**.

## Conceptos

### Imagen vs contenedor
- **Imagen:** el paquete ya construido (app + dependencias), guardado en un registro. No se ejecuta por sí misma.
- **Contenedor:** una imagen **en ejecución**. De una misma imagen se pueden arrancar muchos contenedores iguales.

### Registros de imágenes
| Registro | ¿Credenciales? |
|---|---|
| **MCR** (Microsoft Container Registry) | No, público |
| **Docker Hub** (imágenes públicas) | No, pero con límite de descargas |
| **ACR** (Azure Container Registry) | Sí, privado |

- Para que ACI (o App Service, Container Apps) descargue de un ACR privado: **Admin user** del ACR (usuario y contraseña compartidos) o, mejor, **identidad administrada con el rol AcrPull** (sin secretos, mínimo privilegio).
- El *dedicated data endpoint* del ACR es una opción de red/firewall, no da permisos.

### Identidad administrada
- El recurso pide un **token temporal** al endpoint interno IMDS (`169.254.169.254`), accesible solo desde dentro del recurso. Azure rota las credenciales; no hay contraseña que filtrar.
- Un token robado caduca, pero si el atacante controla el recurso puede pedir otros → **mínimo privilegio** y **monitorización**.

### ACI
- Contenedores sueltos, sin orquestación ni escalado automático; se paga **por segundo**.
- Admite contenedores **Linux y Windows**.
- **Restart policy:** Always, OnFailure (por defecto en el portal) o Never (tareas que terminan).
- Usos reales: tareas programadas o puntuales (convertir documentos cada noche y subirlos a un blob), scripts de datos, agentes de compilación de CI/CD, demos, desbordar un clúster AKS (*virtual nodes*).
