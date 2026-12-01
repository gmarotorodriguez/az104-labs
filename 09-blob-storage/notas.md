# Lab 09 – Almacenamiento para el sitio web público (Blob Storage)

**Escenario:** la web de la empresa sirve imágenes, vídeos y documentos a clientes de todo el mundo. Hace falta alta disponibilidad, acceso público sin login, poder recuperar archivos borrados y guardar el historial de versiones.

**Región:** `switzerlandnorth` (emparejada con `switzerlandwest`), necesaria para RA-GRS. Las regiones sin pareja (como Spain Central) no ofrecen GRS.

**Coste:** céntimos. Duración: ~30 min.

## Qué se ha hecho

| Paso | Qué | Dónde en el portal |
|---|---|---|
| 1 | Cuenta StorageV2 con **RA-GRS**, acceso anónimo permitido y TLS 1.2 | *Data management → Redundancy*, *Settings → Configuration* |
| 2 | Contenedor `public` con nivel de acceso **Blob** | *Containers → Change access level* |
| 3 | Subir `prueba.txt` y abrirlo con `curl` sin credenciales | *Containers → public → Upload* |
| 4 | **Soft delete** de blobs (21 días): borrar y restaurar | *Data management → Data protection* |
| 5 | **Versioning** + soft delete de contenedores (7 días) | *Data management → Data protection*, pestaña *Versions* del blob |

## Conceptos

### Redundancia
- **LRS:** 3 copias en un centro de datos.
- **ZRS:** 3 copias en 3 zonas de la misma región.
- **GRS:** 3 copias en la región principal + 3 en la **región emparejada**.
- **RA-GRS:** GRS + **lectura** de la copia secundaria.
- **GZRS / RA-GZRS:** ZRS en la principal + copia en la emparejada.
- La región emparejada **la fija Microsoft**; tú no la eliges.

### Acceso anónimo: dos llaves
1. **Cuenta:** *Allow blob anonymous access* = interruptor general. Solo **permite** que haya contenedores públicos.
2. **Contenedor:** nivel de acceso.

| Nivel | Sin login se puede… |
|---|---|
| **Private** | Nada (hay que identificarse con clave, SAS o Entra ID). |
| **Blob** | Leer un blob conociendo su URL exacta, **sin listar**. |
| **Container** | Leer **y listar** todo el contenedor. |

> Private ≠ "sin internet". Desde dónde se entra se controla con el **firewall** o un **private endpoint**.

### URL de los servicios
`https://<cuenta>.blob.core.windows.net/<contenedor>/<blob>`
Otros: `.file.` (Azure Files), `.queue.`, `.table.`, `.dfs.` (Data Lake Gen2).

### Credenciales para operaciones de datos
| Credencial | Notas |
|---|---|
| **Clave de cuenta** | Acceso total, no caduca, **no identifica a nadie**. Se puede prohibir con *Allow storage account key access = Disabled*. |
| **SAS** | Permisos y tiempo limitados. Si se regenera la clave que la firmó, deja de valer. |
| **Entra ID + rol de datos** | La recomendada: sabes **quién** hizo qué. |

### Roles: claves frente a datos
- **Claves (listKeys / regenerateKey):** Owner, Contributor, Storage Account Contributor, Storage Account Key Operator Service Role (mínimo privilegio).
- **Datos (leer/escribir blobs):** Storage Blob Data Reader / Contributor / Owner.
- Owner **no** tiene DataActions: con `--auth-mode login` no podría subir blobs sin un rol *Storage Blob Data*.

### Soft delete
- **Blobs:** guarda lo borrado X días (1–365) antes de eliminarlo para siempre. Ver con *Show active and deleted blobs* → *Undelete*.
- **Contenedores:** protege si se borra el contenedor entero.
- En empresas se obliga con **Azure Policy** (Audit / DeployIfNotExists / Modify).

### Versioning
- Cada escritura sobre un blob (sobrescribir, modificar, borrar) guarda automáticamente la versión anterior, de solo lectura.
- Restaurar: pestaña *Versions* → *Make current version*.
- Las versiones ocupan espacio y se pagan → combinar con **lifecycle management**.
- Solo en **block blobs**.

### Tipos de blob
| Tipo | Uso |
|---|---|
| **Block** | Archivos normales (imágenes, vídeos, PDF). |
| **Append** | Solo añadir al final → logs. |
| **Page** | Lectura/escritura aleatoria → discos de VM. |

## Obsoleto
- ⚠️ *Azure Active Directory (Azure AD)* → **Microsoft Entra ID** (la CLI aún muestra el nombre antiguo).
- ⚠️ *Public access level* → **anonymous access**.
- ⚠️ *GPv1 (Storage)* → **StorageV2 (GPv2)**.
