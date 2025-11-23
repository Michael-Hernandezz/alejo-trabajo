#!/bin/bash

# ==============================================
# Script de inicio para el proyecto IoT
# ESP32 + SHT31 + Node-RED + MQTT
# ==============================================

set -e  # Salir si hay error

echo "🚀 Iniciando proyecto IoT ESP32 + SHT31..."
echo "==========================================="

# Verificar si Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "❌ Docker no está instalado. Instálalo primero."
    echo "   https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "❌ Docker Compose no está instalado. Instálalo primero."
    echo "   https://docs.docker.com/compose/install/"
    exit 1
fi

# Verificar si existe .env
if [ ! -f ".env" ]; then
    echo "📝 Creando archivo .env desde plantilla..."
    cp .env.example .env
    echo "⚠️  IMPORTANTE: Edita el archivo .env con tus configuraciones antes de continuar"
    echo "   nano .env"
    read -p "   Presiona Enter cuando hayas configurado .env..."
fi

# Crear directorios si no existen
echo "📁 Creando directorios necesarios..."
mkdir -p ./mosquitto/data
mkdir -p ./mosquitto/log
mkdir -p ./node-red/data
mkdir -p ./grafana/provisioning

# Establecer permisos correctos
echo "🔐 Estableciendo permisos..."
# Para Mosquitto (usuario 1883)
sudo chown -R 1883:1883 ./mosquitto/data 2>/dev/null || echo "⚠️  No se pudieron establecer permisos para Mosquitto (ejecutar como root si es necesario)"

# Para Node-RED (usuario 1000)
sudo chown -R 1000:1000 ./node-red/data 2>/dev/null || echo "⚠️  No se pudieron establecer permisos para Node-RED (ejecutar como root si es necesario)"

# Verificar puertos disponibles
echo "🔍 Verificando puertos..."
PORTS=(1880 1883 9001)
for port in "${PORTS[@]}"; do
    if netstat -tuln 2>/dev/null | grep ":$port " > /dev/null; then
        echo "⚠️  Puerto $port ya está en uso. Verifica la configuración."
    else
        echo "✅ Puerto $port disponible"
    fi
done

# Preguntar qué perfil usar
echo ""
echo "📋 Selecciona el modo de ejecución:"
echo "   1) Básico (Node-RED + Mosquitto)"
echo "   2) Completo (Node-RED + Mosquitto + InfluxDB + Grafana)"
read -p "   Opción (1 o 2): " OPTION

case $OPTION in
    1)
        echo "🎯 Modo básico seleccionado"
        COMPOSE_COMMAND="docker-compose up -d"
        ;;
    2)
        echo "🎯 Modo completo seleccionado"
        COMPOSE_COMMAND="docker-compose --profile full up -d"
        ;;
    *)
        echo "❌ Opción inválida. Usando modo básico."
        COMPOSE_COMMAND="docker-compose up -d"
        ;;
esac

# Construir y ejecutar contenedores
echo ""
echo "🏗️  Construyendo imágenes Docker..."
$COMPOSE_COMMAND

# Esperar a que los servicios estén listos
echo "⏳ Esperando a que los servicios inicien..."
sleep 10

# Verificar estado de los servicios
echo ""
echo "📊 Estado de los servicios:"
docker-compose ps

# Mostrar información de acceso
echo ""
echo "🌐 URLs de acceso:"
echo "   📊 Node-RED Dashboard: http://localhost:1880/ui"
echo "   ⚙️  Node-RED Editor: http://localhost:1880"
echo "      Usuario: admin | Contraseña: admin123"
echo ""
echo "   📡 MQTT Broker: localhost:1883"
echo "   🌐 MQTT WebSocket: localhost:9001"

if [ "$OPTION" == "2" ]; then
    echo ""
    echo "   📈 Grafana: http://localhost:3000"
    echo "      Usuario: admin | Contraseña: admin123"
    echo "   📊 InfluxDB: http://localhost:8086"
    echo "      Usuario: admin | Contraseña: admin123456"
fi

echo ""
echo "📝 Para ver los logs en tiempo real:"
echo "   docker-compose logs -f"
echo ""
echo "🛑 Para detener los servicios:"
echo "   ./scripts/stop.sh"
echo ""
echo "✅ ¡Proyecto iniciado correctamente!"
echo "   Configura tu ESP32 con la IP de este servidor y disfruta! 🎉"