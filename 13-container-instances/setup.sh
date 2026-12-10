#!/bin/bash
# Lab 13 - Implement Azure Container Instances (AZ-104 Lab 09b oficial)
# El lab se hizo desde el PORTAL; esto es el equivalente con Azure CLI.

# ---------- Variables ----------
RG=az104-rg9
LOC=spaincentral
ACI=az104-c1
DNS=az104c1$RANDOM            # etiqueta DNS única (sin datos personales)
IMAGE=mcr.microsoft.com/azuredocs/aci-helloworld:latest

# ---------- 1. Grupo de recursos ----------
az group create --name $RG --location $LOC -o table

# ---------- 2. Crear el contenedor ----------
# Imagen pública de MCR: no hacen falta credenciales del registro.
# Con una imagen de un ACR privado: --registry-login-server + identidad con AcrPull (o Admin user).
# El portal desmarcó "Enable container instance logs" (no se crea Log Analytics).
az container create \
  --resource-group $RG \
  --name $ACI \
  --location $LOC \
  --image $IMAGE \
  --os-type Linux \
  --cpu 1 \
  --memory 1.5 \
  --ports 80 \
  --ip-address Public \
  --dns-name-label $DNS \
  --restart-policy OnFailure \
  -o table

# ---------- 3. Comprobar ----------
az container show -g $RG -n $ACI \
  --query "{estado:instanceView.state, fqdn:ipAddress.fqdn}" -o table

# Abrir http://<FQDN> en el navegador (sin HTTPS), recargar varias veces y ver los logs:
az container logs -g $RG -n $ACI

# ---------- 4. Limpieza ----------
# az group delete --name $RG --yes --no-wait
