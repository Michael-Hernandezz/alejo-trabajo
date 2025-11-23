#!/bin/bash

# ==============================================
# Script de parada para el proyecto IoT
# ESP32 + SHT31 + Node-RED + MQTT
# ==============================================

set -e  # Salir si hay error

echo "🛑 Deteniendo proyecto IoT ESP32 + SHT31..."
echo "==========================================="

# Verificar si Docker está corriendo
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker no está corriendo o no está instalado"
    exit 1
fi

# Verificar si existe docker-compose.yml
if [ ! -f "docker-compose.yml" ]; then
    echo "❌ No se encontró docker-compose.yml en el directorio actual"
    exit 1
fi

# Mostrar contenedores actuales
echo "📊 Contenedores actualmente ejecutándose:"
docker-compose ps

echo ""
read -p "¿Deseas detener todos los servicios? (y/N): " CONFIRM

if [ "$CONFIRM" != "y" ] && [ "$CONFIRM" != "Y" ]; then
    echo "❌ Operación cancelada"
    exit 0
fi

# Detener servicios
echo "🔄 Deteniendo servicios..."
docker-compose down

# Preguntar si eliminar volúmenes
echo ""
echo "📦 Los datos persistentes se mantienen en volúmenes Docker"
read -p "¿Deseas eliminar también los datos (volúmenes)? (y/N): " DELETE_VOLUMES

if [ "$DELETE_VOLUMES" == "y" ] || [ "$DELETE_VOLUMES" == "Y" ]; then
    echo "🗑️  Eliminando volúmenes..."
    docker-compose down -v
    echo "⚠️  ¡ATENCIÓN! Todos los datos han sido eliminados (flows, configuraciones, logs)"
else
    echo "💾 Los datos se mantienen seguros en los volúmenes"
fi

# Preguntar si eliminar imágenes
echo ""
read -p "¿Deseas eliminar las imágenes Docker construidas? (y/N): " DELETE_IMAGES

if [ "$DELETE_IMAGES" == "y" ] || [ "$DELETE_IMAGES" == "Y" ]; then
    echo "🗑️  Eliminando imágenes del proyecto..."
    
    # Obtener el nombre del proyecto
    PROJECT_NAME=$(docker-compose config --services | head -1 | xargs docker-compose images -q | head -1 | xargs docker inspect --format='{{index .RepoTags 0}}' | cut -d':' -f1 | cut -d'/' -f1 2>/dev/null || echo "iot-esp32-sht31")
    
    # Eliminar imágenes del proyecto
    docker images --filter "reference=${PROJECT_NAME}*" -q | xargs -r docker rmi -f
    
    echo "✅ Imágenes eliminadas"
fi

# Limpiar recursos no utilizados (opcional)
echo ""
read -p "¿Deseas limpiar recursos Docker no utilizados? (y/N): " CLEANUP

if [ "$CLEANUP" == "y" ] || [ "$CLEANUP" == "Y" ]; then
    echo "🧹 Limpiando recursos no utilizados..."
    docker system prune -f
    echo "✅ Limpieza completada"
fi

echo ""
echo "✅ Proyecto detenido correctamente"
echo ""
echo "📝 Para volver a iniciar:"
echo "   ./scripts/start.sh"
echo ""
echo "📊 Para ver el estado actual:"
echo "   docker-compose ps"
echo ""
echo "🔍 Para ver volúmenes restantes:"
echo "   docker volume ls | grep iot-esp32-sht31"