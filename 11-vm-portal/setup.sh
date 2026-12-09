#!/bin/bash
# Lab 11 - Crear una máquina virtual Linux (Ubuntu) y conectarse por SSH
# Microsoft Learn: "Creación de una máquina virtual desde Azure Portal"
# El lab se hizo desde el PORTAL; esto es el equivalente con Azure CLI.

# ---------- Variables ----------
RG=rg-az104-vm1
LOC=spaincentral
VM=test-ubuntu-vm
SIZE=Standard_B2s_v2            # el tamaño por defecto (DS1_v2) no estaba disponible para la suscripción
USER=azureuser

# ---------- 1. Grupo de recursos ----------
az group create --name $RG --location $LOC -o table

# ---------- 2. Crear la VM ----------
# --generate-ssh-keys: crea el par de claves en ~/.ssh si no existe (la privada NUNCA se sube a GitHub)
# --public-ip-sku Standard: IP pública estándar
# El portal abrió el puerto 22 a internet; con CLI se hace con --nsg-rule SSH (por defecto en Linux)
az vm create \
  --resource-group $RG \
  --name $VM \
  --location $LOC \
  --image Ubuntu2404 \
  --size $SIZE \
  --security-type Standard \
  --admin-username $USER \
  --authentication-type ssh \
  --generate-ssh-keys \
  --public-ip-sku Standard \
  --nsg-rule SSH \
  -o table

# Ver estado, tamaño e IP pública
az vm show -d -g $RG -n $VM \
  --query "{estado:powerState, tamano:hardwareProfile.vmSize, ipPublica:publicIps, ipPrivada:privateIps}" -o table

# ---------- 3. Conectarse por SSH ----------
# Desde PowerShell en Windows con la clave descargada del portal:
#   cd $HOME\Downloads
#   icacls .\test-ubuntu-vm_key.pem /inheritance:r
#   icacls .\test-ubuntu-vm_key.pem /grant:r "$($env:USERNAME):(R)"
#   ssh -i .\test-ubuntu-vm_key.pem azureuser@<IP_PUBLICA>
#
# Dentro de la VM:
#   hostname ; uname -a ; ip a ; free -h ; exit

# ---------- 4. Limpieza ----------
# az group delete --name $RG --yes --no-wait
# az group exists --name $RG
# Borrar también la clave privada .pem del PC
