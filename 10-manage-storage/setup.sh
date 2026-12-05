#!/bin/bash
# Lab 10 - Manage Azure Storage (AZ-104 Lab 07 oficial)
# Cuenta RA-GRS con firewall, lifecycle, contenedor privado con inmutabilidad,
# SAS de delegación de usuario, Azure Files y restricción por VNet (service endpoint).
#
# NOTA: lo marcado como (PORTAL) se hizo desde el portal porque son operaciones
# del plano de DATOS y el firewall solo admitía la IP de casa (Cloud Shell sale con otra IP).

# ---------- Variables ----------
RG=az104-rg7
LOC=switzerlandnorth            # región emparejada (switzerlandwest) -> admite RA-GRS
SA=az104st$RANDOM
echo "Cuenta: $SA"

# ================= TAREA 1: cuenta de almacenamiento =================
az group create --name $RG --location $LOC -o table

# Privada desde el principio: sin acceso anónimo y sin acceso de red pública
az storage account create \
  --name $SA \
  --resource-group $RG \
  --location $LOC \
  --sku Standard_RAGRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --public-network-access Disabled \
  -o none

az storage account show --name $SA --resource-group $RG \
  --query "{sku:sku.name, secundaria:secondaryLocation, anonimo:allowBlobPublicAccess, redPublica:publicNetworkAccess, tls:minimumTlsVersion}" -o table

# Firewall: habilitar solo redes seleccionadas + la IP de casa
# (PORTAL) Networking -> Manage -> Enable from selected networks -> Add your client IPv4 address
# Equivalente CLI:
# az storage account update -n $SA -g $RG --public-network-access Enabled --default-action Deny
# az storage account network-rule add -g $RG --account-name $SA --ip-address <MI_IP>

az storage account show --name $SA --resource-group $RG \
  --query "{redPublica:publicNetworkAccess, porDefecto:networkRuleSet.defaultAction, numIPs:length(networkRuleSet.ipRules)}" -o table

# Lifecycle: mover a Cool los block blobs no modificados en 30 días
# (PORTAL) Lifecycle management -> Add a rule "Movetocool"
az storage account management-policy create --account-name $SA --resource-group $RG \
  --policy @lifecycle.json -o none

az storage account management-policy show --account-name $SA --resource-group $RG \
  --query "policy.rules[0].definition.actions.baseBlob.{cool:tierToCool.daysAfterModificationGreaterThan, cold:tierToCold.daysAfterModificationGreaterThan}" -o table

# ================= TAREA 2: blob privado e inmutable =================
# Plano de gestión (ARM): el firewall de la cuenta no le afecta
az storage container-rm create \
  --storage-account $SA --resource-group $RG \
  --name data --public-access off -o table

# Retención por tiempo 180 días (queda Unlocked). NUNCA ejecutar "lock".
az storage container immutability-policy create \
  --account-name $SA --resource-group $RG \
  --container-name data --period 180 -o table

az storage container immutability-policy show \
  --account-name $SA --resource-group $RG --container-name data \
  --query "{dias:immutabilityPeriodSinceCreationInDays, estado:state}" -o table

# Acceso por clave compartida (vacío = activado por defecto)
az storage account show -n $SA -g $RG --query allowSharedKeyAccess -o tsv

# Roles de DATOS para el usuario (Owner no tiene DataActions)
# (PORTAL) Access control (IAM) -> Add role assignment
# Equivalente CLI:
# SCOPE=$(az storage account show -n $SA -g $RG --query id -o tsv)
# az role assignment create --assignee <USUARIO_UPN> --role "Storage Blob Data Contributor" --scope $SCOPE
# az role assignment create --assignee <USUARIO_UPN> --role "Storage File Data Privileged Contributor" --scope $SCOPE
az role assignment list --scope $(az storage account show -n $SA -g $RG --query id -o tsv) \
  --query "[].roleDefinitionName" -o table

# (PORTAL) Subir hola.txt a data/securitytest (Block blob, 4 MiB, Hot)
# Crear el archivo en Windows (PowerShell):
#   cd ([Environment]::GetFolderPath("Desktop")); echo "Hola mundo" > hola.txt
# Abrir la URL en incógnito -> PublicAccessNotPermitted (contenedor privado)

# (PORTAL) Generate SAS: User delegation key, Read, inicio ayer, fin mañana, HTTPS only
# Equivalente CLI (NO guardar ni compartir la URL resultante: lleva el token):
# az storage blob generate-sas --account-name $SA --container-name data \
#   --name securitytest/hola.txt --permissions r --expiry <FECHA_UTC> \
#   --auth-mode login --as-user --https-only --full-uri -o tsv

# ================= TAREA 3: Azure Files + restricción por VNet =================
az storage share-rm create \
  --storage-account $SA --resource-group $RG \
  --name share1 --access-tier TransactionOptimized -o table

# (PORTAL) Storage browser -> File shares -> share1 -> Add directory "docs" -> Upload hola.txt

# VNet con service endpoint a Microsoft.Storage en la subred default
az network vnet create -g $RG -n vnet1 -l $LOC \
  --address-prefix 10.0.0.0/16 \
  --subnet-name default --subnet-prefixes 10.0.0.0/24 -o none

az network vnet subnet update -g $RG --vnet-name vnet1 -n default \
  --service-endpoints Microsoft.Storage -o none

# Permitir la subred en el firewall de la cuenta y quitar la IP de casa (sin mostrarla)
az storage account network-rule add -g $RG --account-name $SA \
  --vnet-name vnet1 --subnet default -o none

MI_IP=$(az storage account network-rule list -g $RG --account-name $SA --query "ipRules[0].ipAddressOrRange" -o tsv)
az storage account network-rule remove -g $RG --account-name $SA --ip-address $MI_IP -o none

az storage account show -n $SA -g $RG \
  --query "{porDefecto:networkRuleSet.defaultAction, numIPs:length(networkRuleSet.ipRules), numVNets:length(networkRuleSet.virtualNetworkRules)}" -o table

# (PORTAL) Storage browser -> Refresh -> 403 "This request is not authorized" (la IP de casa ya no está permitida)

# ================= LIMPIEZA =================
# 1) Borrar la política de inmutabilidad (solo posible porque está Unlocked)
# ETAG=$(az storage container immutability-policy show --account-name $SA -g $RG --container-name data --query etag -o tsv)
# az storage container immutability-policy delete --account-name $SA -g $RG --container-name data --if-match "$ETAG"
# 2) Borrar el grupo de recursos
# az group delete --name $RG --yes --no-wait
# az group exists --name $RG
