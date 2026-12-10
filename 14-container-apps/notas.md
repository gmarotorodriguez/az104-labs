# Lab 14 – Implement Azure Container Apps (AZ-104 Lab 09c oficial)

**Escenario:** llevar una web a la nube sin administrar servidores, evaluando Azure Container Apps (plataforma serverless para apps y microservicios en contenedores).

**Región:** `spaincentral`. **Perfil:** Consumption (0,25 vCPU, 0,5 GiB). **Coste:** céntimos (se borró al terminar).

## Qué se ha hecho

| Tarea | Qué | Dónde en el portal |
|---|---|---|
| 1 | Container App `my-app` en un entorno nuevo `my-environment` | Container Apps → Create → Container App |
| 1 | Imagen de inicio rápido **Simple hello world container** (`mcr.microsoft.com/k8se/quickstart:latest`) | Container |
| 1 | Ingress habilitado, tráfico desde cualquier lugar, puerto 80 | Container → Application ingress settings |
| 2 | Estado **Running** y web "Your container app is running with a Hello World image" desde la Application URL | Overview |

## Observaciones

- El ejercicio ya no aparece en el módulo de Microsoft Learn, pero sigue en el repositorio oficial de labs del AZ-104 (Lab 09c).
- La Application URL ya viene con **HTTPS** y certificado gestionado gracias al *ingress* (en ACI solo había HTTP).
- Al crear el entorno desde el portal se crea por defecto un **Log Analytics workspace**; se borra con el grupo de recursos.

## Conceptos

### Container Apps
- **Serverless con orquestación** (por debajo Kubernetes, KEDA y Envoy, gestionados por Microsoft).
- **Solo contenedores Linux.**
- **Entorno (environment):** límite compartido de red y logs para varias apps.
- **Ingress:** la entrada de tráfico; recibe las peticiones y las reparte entre las réplicas. Externo (internet) o interno (solo el entorno/VNet).
- **Réplicas:** copias del contenedor que escalan según HTTP, CPU o eventos (por ejemplo, mensajes en una cola), y pueden **escalar a cero**.
- **Revisiones:** versiones de la app; se puede repartir el tráfico entre ellas (despliegue canario, como el *Traffic %* de las ranuras de App Service).

### ¿Qué servicio usar?
| Servicio | Cuándo | Windows |
|---|---|---|
| **ACI** | Tarea corta, simple, sin orquestación (pago por segundo) | Sí |
| **Container Apps** | Microservicios y APIs que escalan por demanda o eventos, incluso a cero | No |
| **App Service** | Web clásica, con código o contenedor, ranuras | Sí |
| **AKS** | Control total de Kubernetes | Sí (grupos de nodos Windows) |

- Ejemplos reales: tienda online con un microservicio por función (catálogo, carrito, pagos) que pasa de 1 a 30 réplicas en Black Friday; un *worker* que procesa una cola de Queue Storage y escala según los mensajes pendientes.
- Si lo que hay que escalar son VMs, el servicio es **VM Scale Sets**.
