#!/bin/bash
# Lab 12 - Implement Web Apps (AZ-104 Lab 09a oficial)
# Web App PHP en Linux, ranura de staging, despliegue desde Git externo,
# swap de ranuras y escalado automático.
# El lab se hizo desde el PORTAL; esto es el equivalente con Azure CLI.

# ---------- Variables ----------
RG=az104-rg9
LOC=spaincentral
PLAN=asp-az104-web
APP=az104web$RANDOM            # nombre único en todo Azure
REPO=https://github.com/Azure-Samples/php-docs-hello-world
echo "Web App: $APP"

# ---------- Tarea 1: plan + web app ----------
az group create --name $RG --location $LOC -o table

# Premium v3 (P0v3): mínimo Standard para ranuras y escalado automático.
# P1v3 dio error de cuota en la suscripción de estudiante; P0v3 funcionó.
az appservice plan create --resource-group $RG --name $PLAN \
  --location $LOC --is-linux --sku P0V3 -o table

az webapp create --resource-group $RG --plan $PLAN --name $APP \
  --runtime "PHP:8.5" -o none

az webapp show -g $RG -n $APP --query "{app:name, dominio:defaultHostName, estado:state}" -o table

# ---------- Tarea 2: ranura de staging ----------
az webapp deployment slot create --resource-group $RG --name $APP --slot staging -o table

# ---------- Tarea 3: desplegar en staging desde Git externo ----------
# Activar autenticación básica de SCM en la ranura (solo para el lab; en producción se deja desactivada)
az resource update --resource-group $RG --namespace Microsoft.Web \
  --resource-type basicPublishingCredentialsPolicies --name scm \
  --parent sites/$APP/slots/staging --set properties.allow=true -o none

# Despliegue manual (push) desde un repositorio público
az webapp deployment source config --resource-group $RG --name $APP --slot staging \
  --repo-url $REPO --branch master --manual-integration -o none

# Comprobar: la URL de staging debe mostrar "Hello World!"
az webapp show -g $RG -n $APP --slot staging --query defaultHostName -o tsv

# ---------- Tarea 4: swap staging <-> production ----------
az webapp deployment slot swap --resource-group $RG --name $APP --slot staging --target-slot production
# Producción muestra ahora "Hello World!"; staging tiene el contenido anterior de producción (vacío)

# ---------- Tarea 5: escalado automático ----------
# Primero el plan (escalado elástico, máximo 2 instancias) y después la app
az appservice plan update --resource-group $RG --name $PLAN \
  --elastic-scale true --max-elastic-worker-count 2 \
  --query "{plan:name, escaladoElastico:elasticScaleEnabled, maxInstancias:maximumElasticWorkerCount}" -o table

az webapp update --resource-group $RG --name $APP --slot staging --minimum-elastic-instance-count 1 -o none

# Portal: Scale out (App Service plan) -> Automatic -> Maximum burst 2
# (La prueba de carga con Azure Load Testing se omitió por coste.)

# ---------- Limpieza ----------
# az group delete --name $RG --yes --no-wait
# az group exists --name $RG
