#!/bin/bash

# ==============================================
# Script de backup para el proyecto IoT
# ESP32 + SHT31 + Node-RED + MQTT
# ==============================================

set -e  # Salir si hay error

# Configuraciones
BACKUP_DIR="./backups"
PROJECT_NAME="iot-esp32-sht31"
DATE=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="${PROJECT_NAME}_backup_${DATE}.tar.gz"

echo "💾 Creando backup del proyecto IoT..."
echo "===================================="

# Crear directorio de backup si no existe
mkdir -p "$BACKUP_DIR"

# Verificar si Docker está corriendo
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker no está corriendo"
    exit 1
fi

echo "📦 Información del backup:"
echo "   Archivo: $BACKUP_FILE"
echo "   Ubicación: $(pwd)/$BACKUP_DIR/"
echo "   Fecha: $(date)"
echo ""

# Crear backup de volúmenes Docker
echo "🗂️  Haciendo backup de volúmenes Docker..."

# Lista de volúmenes a respaldar
VOLUMES=(
    "${PROJECT_NAME}_mosquitto_data"
    "${PROJECT_NAME}_mosquitto_log"
    "${PROJECT_NAME}_nodered_data"
    "${PROJECT_NAME}_influxdb_data"
    "${PROJECT_NAME}_influxdb_config"
    "${PROJECT_NAME}_grafana_data"
)

# Crear directorio temporal para el backup
TEMP_BACKUP_DIR="/tmp/iot_backup_${DATE}"
mkdir -p "$TEMP_BACKUP_DIR"

for volume in "${VOLUMES[@]}"; do
    if docker volume ls -q | grep -q "^${volume}$"; then
        echo "📂 Respaldando volumen: $volume"
        
        # Crear directorio para este volumen
        mkdir -p "$TEMP_BACKUP_DIR/volumes/$(basename $volume)"
        
        # Crear backup del volumen
        docker run --rm \
            -v "$volume":/source:ro \
            -v "$TEMP_BACKUP_DIR/volumes/$(basename $volume)":/backup \
            alpine:latest \
            sh -c "cd /source && tar czf /backup/data.tar.gz ."
        
        echo "✅ $volume respaldado"
    else
        echo "⚠️  Volumen $volume no encontrado (omitiendo)"
    fi
done

# Backup de archivos de configuración
echo "⚙️  Respaldando archivos de configuración..."
mkdir -p "$TEMP_BACKUP_DIR/config"

# Copiar archivos importantes
cp docker-compose.yml "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  docker-compose.yml no encontrado"
cp .env "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  .env no encontrado"
cp .env.example "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  .env.example no encontrado"
cp README.md "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  README.md no encontrado"

# Copiar directorios de configuración
cp -r node-red/ "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  Directorio node-red/ no encontrado"
cp -r mosquitto/ "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  Directorio mosquitto/ no encontrado"
cp -r scripts/ "$TEMP_BACKUP_DIR/config/" 2>/dev/null || echo "⚠️  Directorio scripts/ no encontrado"

# Crear información del backup
echo "📝 Creando información del backup..."
cat > "$TEMP_BACKUP_DIR/backup_info.txt" << EOF
Backup del Proyecto IoT ESP32 + SHT31
=====================================

Fecha de creación: $(date)
Versión del proyecto: 1.0.0
Sistema: $(uname -a)

Contenedores en el momento del backup:
$(docker-compose ps 2>/dev/null || echo "No hay contenedores ejecutándose")

Volúmenes respaldados:
$(for vol in "${VOLUMES[@]}"; do
    if docker volume ls -q | grep -q "^${vol}$"; then
        echo "✅ $vol"
    else
        echo "❌ $vol (no encontrado)"
    fi
done)

Instrucciones para restaurar:
1. Extraer el backup: tar -xzf $BACKUP_FILE
2. Copiar archivos de configuración al directorio del proyecto
3. Restaurar volúmenes con el script restore.sh (si está incluido)
4. Ejecutar: docker-compose up -d

EOF

# Crear el archivo tar.gz final
echo "🗜️  Comprimiendo backup..."
cd "$TEMP_BACKUP_DIR/.."
tar -czf "$(pwd)/$BACKUP_DIR/$BACKUP_FILE" "iot_backup_${DATE}/"

# Limpiar archivos temporales
echo "🧹 Limpiando archivos temporales..."
rm -rf "$TEMP_BACKUP_DIR"

# Mostrar información final
BACKUP_SIZE=$(du -h "$BACKUP_DIR/$BACKUP_FILE" | cut -f1)
echo ""
echo "✅ Backup completado exitosamente!"
echo "📁 Archivo: $BACKUP_DIR/$BACKUP_FILE"
echo "📏 Tamaño: $BACKUP_SIZE"
echo ""

# Limpiar backups antiguos (opcional)
echo "🗑️  Limpieza de backups antiguos..."
read -p "¿Mantener solo los últimos 5 backups? (Y/n): " CLEANUP_OLD

if [ "$CLEANUP_OLD" != "n" ] && [ "$CLEANUP_OLD" != "N" ]; then
    echo "🧹 Eliminando backups antiguos..."
    cd "$BACKUP_DIR"
    ls -t ${PROJECT_NAME}_backup_*.tar.gz | tail -n +6 | xargs -r rm -f
    echo "✅ Limpieza completada"
fi

echo ""
echo "📋 Instrucciones para restaurar:"
echo "   1. Copiar el archivo $BACKUP_FILE al servidor destino"
echo "   2. Extraer: tar -xzf $BACKUP_FILE"
echo "   3. Seguir las instrucciones en backup_info.txt"
echo ""
echo "💡 Tip: Programa este script en crontab para backups automáticos:"
echo "   0 2 * * * /ruta/al/proyecto/scripts/backup.sh"