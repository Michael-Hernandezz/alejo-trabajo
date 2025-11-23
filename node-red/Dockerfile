# Usar la imagen oficial de Node-RED
FROM nodered/node-red:latest

# Información del mantenedor
LABEL maintainer="Tu Nombre <tu.email@ejemplo.com>"
LABEL description="Node-RED personalizado para IoT con MQTT"

# Cambiar a usuario root temporalmente
USER root

# Instalar dependencias adicionales si es necesario
RUN npm install --unsafe-perm --no-update-notifier --no-fund \
    node-red-dashboard@3.6.0

# Copiar archivos de configuración
COPY --chown=node-red:node-red settings.js /data/
COPY --chown=node-red:node-red flows.json /data/

# Volver al usuario node-red
USER node-red

# Exponer puerto
EXPOSE 1880

# Comando de inicio (usa el comando por defecto de la imagen base)