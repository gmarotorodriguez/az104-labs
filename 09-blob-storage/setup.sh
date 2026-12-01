#!/bin/bash
# Lab 09 - Almacenamiento para el sitio web público (Blob Storage)
# Microsoft Learn: "Proporcionar almacenamiento para el sitio web público"
# Cuenta con alta disponibilidad (RA-GRS), contenedor con acceso anónimo,
# soft delete (21 días) y versionado de blobs.

# ---------- Variables ----------
RG=rg-az104-storage
LOC=switzerlandnorth          # región con pareja (Switzerland West) -> admite RA-GRS
SA=publicweb$RANDOM           # nombre único: 3-24 caracteres, minúsculas y números
echo "Cuenta de almacenamiento: $SA"

# ---------- 1. Grupo de recursos y cuenta de almacenamiento ----------
az group create --name $RG --location $LOC -o table

az storage account create \
  --name $SA \
  --resource-group $RG \
  --location $LOC \
  --sku Standard_RAGRS \
  --kind StorageV2 \
  --allow-blob-public-access true \
  -o table

# Buena práctica: TLS mínimo 1.2 (la CLI la creó con TLS1_0)
az storage account update --name $SA --resource-group $RG \
  --min-tls-version TLS1_2 --query minimumTlsVersion -o tsv

# Comprobar redundancia, regiones y acceso anónimo permitido
az storage account show --name $SA --resource-group $RG \
  --query "{sku:sku.name, primaria:primaryLocation, secundaria:secondaryLocation, anonimo:allowBlobPublicAccess}" \
  -o table

# ---------- 2. Contenedor "public" con acceso anónimo nivel Blob ----------
# container-rm = plano de gestión (ARM), no necesita claves
az storage container-rm create \
  --storage-account $SA \
  --resource-group $RG \
  --name public \
  --public-access blob \
  -o table

# ---------- 3. Subir un archivo y probar el acceso anónimo ----------
echo "Hola, soy la version 1" > ~/prueba.txt

# --auth-mode key: la CLI obtiene la clave de la cuenta (listKeys) y firma con ella
az storage blob upload \
  --account-name $SA \
  --container-name public \
  --name prueba.txt \
  --file ~/prueba.txt \
  --auth-mode key \
  -o table

URL="https://$SA.blob.core.windows.net/public/prueba.txt"
curl $URL                                                              # funciona sin credenciales
curl "https://$SA.blob.core.windows.net/public?restype=container&comp=list"   # ResourceNotFound: nivel Blob no permite listar

# ---------- 4. Soft delete de blobs (21 días) ----------
az storage account blob-service-properties update \
  --account-name $SA --resource-group $RG \
  --enable-delete-retention true \
  --delete-retention-days 21 \
  -o none

az storage blob delete --account-name $SA --container-name public --name prueba.txt --auth-mode key
curl $URL                                                              # BlobNotFound

# Listar incluyendo borrados (d = deleted)
az storage blob list --account-name $SA --container-name public \
  --include d --auth-mode key \
  --query "[].{nombre:name, borrado:deleted}" -o table

# Restaurar (en el lab se hizo desde el portal: Show active and deleted blobs -> ... -> Undelete)
az storage blob undelete --account-name $SA --container-name public --name prueba.txt --auth-mode key
curl $URL                                                              # vuelve a funcionar

# ---------- 5. Versionado + soft delete de contenedores (7 días) ----------
az storage account blob-service-properties update \
  --account-name $SA --resource-group $RG \
  --enable-versioning true \
  --enable-container-delete-retention true \
  --container-delete-retention-days 7 \
  -o none

az storage account blob-service-properties show \
  --account-name $SA --resource-group $RG \
  --query "{versiones:isVersioningEnabled, blobs:deleteRetentionPolicy.days, contenedores:containerDeleteRetentionPolicy.days}" \
  -o table

# Sobrescribir el mismo blob -> Azure guarda la versión anterior automáticamente
echo "Hola, soy la version 2" > ~/prueba.txt
az storage blob upload --account-name $SA --container-name public \
  --name prueba.txt --file ~/prueba.txt --auth-mode key --overwrite -o none
curl $URL

# Listar versiones (v = versions)
az storage blob list --account-name $SA --container-name public \
  --include v --auth-mode key \
  --query "[].{nombre:name, version:versionId, actual:isCurrentVersion}" -o table

# ---------- 6. Limpieza ----------
# az group delete --name $RG --yes --no-wait
# az group exists --name $RG
