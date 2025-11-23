# ==============================================
# Script simple de inicio para el proyecto IoT
# ESP32 + SHT31 + Node-RED + MQTT
# ==============================================

Write-Host "🚀 Iniciando proyecto IoT ESP32 + SHT31..." -ForegroundColor Green
Write-Host "===========================================" -ForegroundColor Green

# Verificar Docker
Write-Host "🔍 Verificando Docker..." -ForegroundColor Blue
try {
    docker --version
    Write-Host "✅ Docker OK" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker no encontrado. Instala Docker Desktop primero." -ForegroundColor Red
    exit 1
}

# Verificar archivo .env
if (Test-Path ".\.env") {
    Write-Host "✅ Archivo .env encontrado" -ForegroundColor Green
}
else {
    Write-Host "❌ Archivo .env no encontrado. Creando desde plantilla..." -ForegroundColor Yellow
    if (Test-Path ".\.env.example") {
        Copy-Item ".\.env.example" ".\.env"
        Write-Host "📝 Edita el archivo .env y ejecuta el script nuevamente" -ForegroundColor Cyan
        exit 1
    }
    else {
        Write-Host "❌ Archivo .env.example no encontrado" -ForegroundColor Red
        exit 1
    }
}

# Crear directorios necesarios
Write-Host "📁 Creando directorios..." -ForegroundColor Blue
$directories = @("mosquitto\data", "mosquitto\log", "node-red\data", "grafana\provisioning")
foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "✅ Creado: $dir" -ForegroundColor Green
    }
}

# Preguntar modo
Write-Host ""
Write-Host "📋 Selecciona el modo:" -ForegroundColor Cyan
Write-Host "   1) Básico (Node-RED + Mosquitto)" -ForegroundColor White
Write-Host "   2) Completo (+ InfluxDB + Grafana)" -ForegroundColor White
$modo = Read-Host "Opción (1 o 2)"

# Ejecutar Docker Compose
Write-Host ""
Write-Host "🏗️ Iniciando contenedores..." -ForegroundColor Blue

if ($modo -eq "2") {
    Write-Host "🎯 Modo completo" -ForegroundColor Green
    docker-compose --profile full up -d
}
else {
    Write-Host "🎯 Modo básico" -ForegroundColor Green
    docker-compose up -d
}

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ ¡Proyecto iniciado!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🌐 URLs disponibles:" -ForegroundColor Cyan
    Write-Host "   📊 Dashboard: http://localhost:1880/ui" -ForegroundColor White
    Write-Host "   ⚙️ Editor: http://localhost:1880 (admin/admin123)" -ForegroundColor White
    Write-Host "   📡 MQTT: localhost:1883" -ForegroundColor White
    
    if ($modo -eq "2") {
        Write-Host "   📈 Grafana: http://localhost:3000 (admin/admin12345)" -ForegroundColor White
    }
    
    Write-Host ""
    Write-Host "📝 Comandos útiles:" -ForegroundColor Yellow
    Write-Host "   docker-compose ps          # Ver estado" -ForegroundColor Gray
    Write-Host "   docker-compose logs -f     # Ver logs" -ForegroundColor Gray
    Write-Host "   docker-compose down        # Detener" -ForegroundColor Gray
    
    # Abrir navegador
    $abrir = Read-Host "¿Abrir dashboard en navegador? (y/N)"
    if ($abrir -eq "y" -or $abrir -eq "Y") {
        Start-Process "http://localhost:1880/ui"
    }
}
else {
    Write-Host ""
    Write-Host "❌ Error iniciando contenedores" -ForegroundColor Red
    Write-Host "💡 Verifica que Docker Desktop esté ejecutándose" -ForegroundColor Yellow
}