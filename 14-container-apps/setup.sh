#!/bin/bash
# Lab 14 - Implement Azure Container Apps (AZ-104 Lab 09c oficial)
# El lab se hizo desde el PORTAL; esto es el equivalente con Azure CLI.

# ---------- Variables ----------
RG=az104-rg9
LOC=spaincentral
ENV=my-environment
APP=my-app
IMAGE=mcr.microsoft.com/k8se/quickstart:latest   # "Simple hello world container" del portal

# ---------- 0. Requisitos ----------
az extension add --name containerapp --upgrade
az provider register --namespace Microsoft.App
az provider register --namespace Microsoft.OperationalInsights

# ---------- 1. Grupo de recursos ----------
az group create --name $RG --location $LOC -o table

# ---------- 2. Entorno de Container Apps ----------
# El entorno es el "límite" compartido (red, logs) de varias apps.
# --logs-destination none: no crea Log Analytics (el portal lo crea por defecto).
az containerapp env create \
  --name $ENV \
  --resource-group $RG \
  --location $LOC \
  --logs-destination none \
  -o table

# ---------- 3. Container App ----------
# Perfil Consumption: 0.25 vCPU / 0.5 GiB, ingress externo en el puerto 80 (HTTPS automático).
az containerapp create \
  --name $APP \
  --resource-group $RG \
  --environment $ENV \
  --image $IMAGE \
  --target-port 80 \
  --ingress external \
  --cpu 0.25 \
  --memory 0.5Gi \
  -o table

# ---------- 4. Comprobar ----------
az containerapp show -g $RG -n $APP \
  --query "{estado:properties.runningStatus, url:properties.configuration.ingress.fqdn}" -o table
# Abrir https://<url> → "Your container app is running with a Hello World image"

# ---------- 5. Limpieza ----------
# az group delete --name $RG --yes --no-wait
