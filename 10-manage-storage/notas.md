# Lab 10 – Manage Azure Storage (AZ-104 Lab 07 oficial)

**Escenario:** cuenta de almacenamiento privada y protegida: firewall, ciclo de vida, contenedor inmutable, acceso temporal con SAS, Azure Files y acceso restringido a una VNet.

**Región:** `switzerlandnorth` (pareja `switzerlandwest`) para RA-GRS. **Coste:** céntimos. **Duración:** ~70 min.

## Qué se ha hecho

| Tarea | Qué | Dónde en el portal |
|---|---|---|
| 1 | Cuenta StorageV2 **RA-GRS**, TLS 1.2, sin acceso anónimo, red pública deshabilitada | Storage accounts → Create |
| 1 | Firewall: **Enabled from selected networks** + IP de casa | Security + networking → Networking |
| 1 | Regla de lifecycle **Movetocool** (30 días → Cool) | Data management → Lifecycle management |
| 2 | Contenedor `data` **Private** + **inmutabilidad** 180 días (Unlocked) | Containers → … → Access policy → Immutable blob storage |
| 2 | Roles de datos: **Storage Blob Data Contributor** y **Storage File Data Privileged Contributor** | Access control (IAM) |
| 2 | Subir `securitytest/hola.txt` y comprobar `PublicAccessNotPermitted` en incógnito | Containers → data → Upload |
| 2 | **User delegation SAS** de solo lectura → el archivo se ve en incógnito | … → Generate SAS |
| 3 | Recurso compartido `share1` (Transaction optimized) + directorio `docs` | Storage browser → File shares |
| 3 | `vnet1/default` con **service endpoint** `Microsoft.Storage`; se quita la IP de casa → **403** en el portal | Virtual networks → Service endpoints; Networking |

## Conceptos

### Dos capas de seguridad independientes
- **Quién** entra (autenticación): anónimo sí/no (`allowBlobPublicAccess`), clave, SAS o Entra ID + rol.
- **Desde dónde** entra (red): `publicNetworkAccess` + firewall (IPs, VNets) o private endpoint.
- Una SAS válida **no** salta el firewall: desde una IP no permitida falla igual.

### Plano de gestión vs plano de datos
| | Gestión | Datos |
|---|---|---|
| Qué | Crear y configurar (contenedores, firewall, políticas) | Leer y escribir blobs y archivos |
| Por dónde | ARM (`management.azure.com`) | La cuenta (`<cuenta>.blob.core.windows.net`) |
| RBAC | **Actions** (Owner, Contributor…) | **DataActions** (Storage Blob/File Data…) |
| ¿Le afecta el firewall de la cuenta? | No | **Sí** |

- Por eso `container-rm` / `share-rm` funcionan desde Cloud Shell aunque el firewall solo admita la IP de casa, y las subidas hay que hacerlas desde el portal.
- La "protección" del plano de gestión: Entra ID (MFA), RBAC, acceso condicional, resource locks, Azure Policy.
- Owner **no** tiene DataActions, pero puede llegar a los datos: listando las claves o asignándose un rol de datos. *Allow storage account key access = Disabled* cierra la vía de las claves.

### Lifecycle management
- Mueve blobs de nivel o los borra según días desde modificación, creación o último acceso.
- Niveles de blob: **Hot → Cool (30 d) → Cold (90 d) → Archive (180 d)**. Cool ≠ Cold (en el portal en español, Cool = "Esporádico").

### Inmutabilidad (WORM)
- *Write Once, Read Many*: durante la retención nadie puede modificar ni borrar los blobs. Solo **Blob Storage**.
- **Time-based retention** (X días) vs **legal hold** (indefinido hasta quitarlo).
- **Unlocked:** ya protege, pero la política se puede cambiar o borrar. **Locked:** la política no se puede quitar, solo alargar, y la cuenta no se puede borrar mientras haya blobs protegidos.

### SAS (Shared Access Signature)
| Tipo | Firmada con | Notas |
|---|---|---|
| **User delegation SAS** | Credenciales de Entra ID | La más segura, solo blobs, máximo 7 días |
| **Service SAS** | Clave de la cuenta | Un servicio |
| **Account SAS** | Clave de la cuenta | Varios servicios |

- Inicio "ayer" para evitar problemas de desfase de reloj.
- Revocar: user delegation → revocar las claves de delegación (anula **todas** las user delegation SAS); firmada con clave → regenerar la clave (rompe todo lo firmado con ella); **stored access policy** → borrar o cambiar la directiva (hasta 5 por contenedor).
- Casos reales: colaborador externo puntual, apps que suben archivos directamente (SAS de escritura de pocos minutos), enlaces de descarga que caducan. Para colaboraciones largas → **invitados B2B** de Entra ID.

### Blob vs Azure Files
- Blob: espacio de nombres **plano**; `securitytest/` es solo parte del nombre. Carpetas reales solo con espacio de nombres jerárquico (Data Lake Gen2).
- Azure Files: sistema de archivos real (SMB/NFS) con directorios de verdad.
- Niveles de Azure Files: **Transaction optimized, Hot, Cool** (HDD, cuenta StorageV2) y **Premium** (SSD, cuenta FileStorage, se paga la capacidad provisionada).

### Service endpoint vs private endpoint
| | Service endpoint | Private endpoint |
|---|---|---|
| IP de la cuenta | Sigue siendo **pública** | Recibe una **IP privada** dentro de la VNet |
| Qué hace | El tráfico de la subred va por la red de Microsoft con la identidad de la subred; el firewall admite esa subred | La cuenta "entra" en tu VNet; se puede desactivar del todo el acceso público |
| On-premises por VPN/ExpressRoute | No | Sí |
| DNS | No hace falta | Zona privada `privatelink.blob.core.windows.net` |
| Coste | Gratis | De pago |

- Un service endpoint se activa **por subred y por servicio**; se pueden permitir varias subredes y VNets en el firewall de la cuenta.

## Obsoleto
- ⚠️ *Azure AD* → **Microsoft Entra ID**.
- ⚠️ *Public access level* → **anonymous access level**.
