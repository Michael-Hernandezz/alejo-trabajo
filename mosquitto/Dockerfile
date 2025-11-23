# Usar la imagen oficial de Eclipse Mosquitto
FROM eclipse-mosquitto:latest

# Información del mantenedor
LABEL maintainer="Tu Nombre <tu.email@ejemplo.com>"
LABEL description="Mosquitto MQTT Broker para proyecto IoT ESP32"

# Variables de entorno
ENV MOSQUITTO_VERSION=2.0.18

# Crear usuario para mosquitto si no existe
USER root

# Instalar dependencias adicionales si es necesario
RUN apk add --no-cache \
    tzdata \
    curl \
    && rm -rf /var/cache/apk/*

# Copiar archivos de configuración
COPY mosquitto.conf /mosquitto/config/mosquitto.conf
COPY passwd /mosquitto/config/passwd
COPY acl /mosquitto/config/acl

# Establecer permisos correctos
RUN chown -R mosquitto:mosquitto /mosquitto/config \
    && chown -R mosquitto:mosquitto /mosquitto/data \
    && chown -R mosquitto:mosquitto /mosquitto/log

# Cambiar al usuario mosquitto
USER mosquitto

# Exponer puertos
# 1883: MQTT estándar
# 9001: MQTT sobre WebSockets
EXPOSE 1883 9001

# Volúmenes para persistencia
VOLUME ["/mosquitto/data", "/mosquitto/log", "/mosquitto/config"]

# Comando de inicio
CMD ["/usr/sbin/mosquitto", "-c", "/mosquitto/config/mosquitto.conf"]