# az104-labs

Laboratorios prácticos de preparación del examen Microsoft AZ-104 (Azure Administrator). Cada carpeta incluye los archivos del laboratorio y un `notas.md` con los pasos, los errores encontrados y lo aprendido.

## Laboratorios

| # | Laboratorio | Contenido |
|---|---|---|
| 01 | [Plantilla ARM](01-plantilla-arm) | Cuenta de almacenamiento con parámetros y salidas, desplegada desde Azure Cloud Shell |
| 02 | [Azure Policy](02-azure-policy) | Ubicaciones permitidas, directiva personalizada de etiqueta (Audit y Deny), efecto Modify con tarea de corrección e identidad administrada, iniciativa, exención y limpieza |
| 03 | [Redes virtuales](03-redes-virtuales) | Hub-and-spoke con Bicep: dos VNets, subredes y peering en los dos sentidos, con what-if previo |
| 04 | [NSG](04-nsg) | Grupos de seguridad de red: reglas predeterminadas, RDP solo desde mi IP, denegar salida a Internet y comportamiento con estado |
| 05 | [Azure DNS](05-dns) | Zona pública con registro A y comprobación con nslookup; zona privada con vínculo de red y registro automático de VMs |
| 06 | [Alias DNS + Load Balancer](06-dns-alias) | Script con Load Balancer Standard, dos VMs con nginx (cloud-init) y registro de alias en el vértice de la zona |
| 07 | [Conectividad entre sitios](07-conectividad-sitios) | Tres VNets en dos regiones, peering regional y global, Network Watcher, Ejecutar comando y ruta personalizada (UDR) |
| 08 | [Rutas y NVA](08-rutas-nva) | Tabla de rutas con UDR hacia una NVA en la DMZ, reenvío IP en NIC y Linux, traceroute y enrutamiento asimétrico |
| 09 | [Blob Storage](09-blob-storage) | Cuenta RA-GRS, contenedor con acceso anónimo (nivel Blob), soft delete de blobs y contenedores, y versionado |
| 10 | [Manage Azure Storage](10-manage-storage) | Firewall por IP y VNet (service endpoint), lifecycle, contenedor inmutable, user delegation SAS y Azure Files |
| 11 | [VM Linux y SSH](11-vm-portal) | VM Ubuntu desde el portal, tamaños restringidos en la suscripción, clave SSH y conexión desde PowerShell |
| 12 | [Web Apps](12-web-apps) | App Service PHP en Linux, ranura de staging, despliegue desde Git externo, swap y escalado automático |
| 13 | [Container Instances](13-container-instances) | ACI con imagen pública de MCR, DNS name label, comprobación por FQDN y logs del contenedor |
| 14 | [Container Apps](14-container-apps) | Container App serverless con entorno, ingress HTTPS y réplicas, comparativa ACI / Container Apps / App Service / AKS |

Repositorio en curso: añado laboratorios a medida que avanzo en el temario.
