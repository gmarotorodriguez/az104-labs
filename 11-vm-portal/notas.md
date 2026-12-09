# Lab 11 – Máquina virtual Linux desde el portal y conexión SSH

**Escenario:** crear una VM Ubuntu desde Azure Portal, conectarse por SSH con clave pública y comprobar su configuración desde dentro.

**Región:** `spaincentral`. **Tamaño:** `Standard_B2s_v2` (2 vCPU, 8 GB). **Coste:** céntimos (se borró al terminar). **Duración:** ~30 min.

## Qué se ha hecho

| Paso | Qué | Dónde |
|---|---|---|
| 1 | VM `test-ubuntu-vm`, Ubuntu Server 24.04 LTS Gen2, x64, sin redundancia de infraestructura | Portal → Create a resource → Virtual machine |
| 2 | Autenticación con **clave pública SSH** (par de claves generado por Azure, privada descargada como `.pem`) | Basics → Administrator account |
| 3 | Puerto de entrada **SSH (22)** abierto | Basics → Inbound port rules |
| 4 | Permisos de la clave privada con `icacls` y conexión con `ssh -i` desde PowerShell | PC con Windows |
| 5 | Comprobaciones dentro de la VM: `hostname`, `uname -a`, `ip a`, `free -h` | SSH |

## Incidencias y soluciones

- **El tamaño por defecto (DS1_v2) no estaba disponible** en Spain Central para la suscripción (`NotAvailableForSubscription`) → *See all sizes* y elegir **B2s_v2**. Las suscripciones de estudiante tienen tamaños restringidos por región.
- **Auto-shutdown** no disponible en esa región para la suscripción → se borró la VM a mano al terminar.
- **`UNPROTECTED PRIVATE KEY FILE`**: OpenSSH rechaza claves privadas que otros usuarios pueden leer. En Windows se corrige con `icacls` (equivalente a `chmod 600` en Linux).

## Conceptos

### Opciones de la pestaña Basics
- **Availability options:** sin redundancia, conjunto de disponibilidad (*availability set*) o zonas de disponibilidad.
- **Security type:** *Standard* o *Trusted launch* (Secure Boot + vTPM, protección contra rootkits; la opción recomendada por defecto).
- **Image:** el sistema operativo (Marketplace). Gen2 = arranque UEFI.
- **Size:** CPU y RAM. Serie **B** = "a ráfagas" (*burstable*), barata para cargas bajas; serie **D** = uso general.
- **Azure Spot:** capacidad sobrante con gran descuento, pero Azure puede **expulsar** la VM en cualquier momento.

### Autenticación SSH con clave
- Azure guarda en la VM la **clave pública**; tú conservas la **privada** (`.pem`).
- La clave privada nunca se comparte ni se sube a repositorios.
- `.pem` es solo un **formato** (texto Base64): puede contener una clave privada SSH o un certificado.

### IP pública vs privada
- Dentro de la VM, `ip a` solo muestra la **IP privada** (`172.16.0.4` en la subred por defecto).
- La **IP pública** no está en el sistema operativo: Azure la asocia a la NIC y hace la traducción por fuera.
- La interfaz extra `enP…` (esclava de `eth0`) corresponde a **Accelerated Networking** (SR-IOV), que da menos latencia.

### Seguridad: puerto 22 abierto a internet
- Válido para un lab corto, **nunca en producción**.
- Alternativas: **Azure Bastion** (conexión por el portal sin IP pública), **Just-In-Time access** (abre el puerto solo cuando se pide y por un tiempo), o limitar el origen de la regla NSG a una IP concreta.

### Estado de la VM y coste
- **Stopped (deallocated)** desde Azure → no se paga el cómputo, solo los discos.
- **Stopped** desde dentro del SO → se sigue pagando la VM.
- **Auto-shutdown** (pestaña Management) apaga la VM a una hora fija para ahorrar.
