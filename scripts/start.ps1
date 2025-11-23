# ==============================================
# Script de inicio para el proyecto IoT
# ESP32 + SHT31 + Node-RED + MQTT
# PowerShell version para Windows
# ==============================================

Write-Host "🚀 Iniciando proyecto IoT ESP32 + SHT31..." -ForegroundColor Green
Write-Host "===========================================" -ForegroundColor Green

# Verificar si Docker está instalado
try {
    $null = docker --version
    Write-Host "✅ Docker encontrado" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker no está instalado. Instálalo primero." -ForegroundColor Red
    Write-Host "   https://docs.docker.com/desktop/install/windows-install/" -ForegroundColor Yellow
    exit 1
}

try {
    $null = docker-compose --version
    Write-Host "✅ Docker Compose encontrado" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker Compose no está instalado o no está en PATH." -ForegroundColor Red
    exit 1
}

# Verificar si existe .env
if (-not (Test-Path ".\.env")) {
    Write-Host "📝 Creando archivo .env desde plantilla..." -ForegroundColor Blue
    Copy-Item ".\.env.example" ".\.env"
    Write-Host "⚠️  IMPORTANTE: Edita el archivo .env con tus configuraciones antes de continuar" -ForegroundColor Yellow
    Write-Host "   notepad .env" -ForegroundColor Cyan
    Read-Host "   Presiona Enter cuando hayas configurado .env"
}
else {
    Write-Host "✅ Archivo .env encontrado" -ForegroundColor Green
}

# Crear directorios si no existen
Write-Host "📁 Creando directorios necesarios..." -ForegroundColor Blue
$dirs = @(
    ".\mosquitto\data",
    ".\mosquitto\log", 
    ".\node-red\data",
    ".\grafana\provisioning"
)

foreach ($dir in $dirs) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Host "✅ Creado: $dir" -ForegroundColor Green
    }
}

# Verificar puertos disponibles
Write-Host "🔍 Verificando puertos..." -ForegroundColor Blue
$ports = @(1880, 1883, 9001)
foreach ($port in $ports) {
    $connection = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue
    if ($connection) {
        Write-Host "⚠️  Puerto $port ya está en uso. Verifica la configuración." -ForegroundColor Yellow
    } else {
        Write-Host "✅ Puerto $port disponible" -ForegroundColor Green
    }
}

# Preguntar qué perfil usar
Write-Host ""
Write-Host "📋 Selecciona el modo de ejecución:" -ForegroundColor Cyan
Write-Host "   1) Básico (Node-RED + Mosquitto)" -ForegroundColor White
Write-Host "   2) Completo (Node-RED + Mosquitto + InfluxDB + Grafana)" -ForegroundColor White
$option = Read-Host "   Opción (1 o 2)"

switch ($option) {
    "1" {
        Write-Host "🎯 Modo básico seleccionado" -ForegroundColor Green
        $composeCommand = "docker-compose up -d"
    }
    "2" {
        Write-Host "🎯 Modo completo seleccionado" -ForegroundColor Green  
        $composeCommand = "docker-compose --profile full up -d"
    }
    default {
        Write-Host "❌ Opción inválida. Usando modo básico." -ForegroundColor Yellow
        $composeCommand = "docker-compose up -d"
    }
}

# Construir y ejecutar contenedores
Write-Host ""
Write-Host "🏗️  Construyendo imágenes Docker..." -ForegroundColor Blue
Invoke-Expression $composeCommand

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error al ejecutar docker-compose" -ForegroundColor Red
    exit 1
}

# Esperar a que los servicios estén listos
Write-Host "⏳ Esperando a que los servicios inicien..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Verificar estado de los servicios
Write-Host ""
Write-Host "📊 Estado de los servicios:" -ForegroundColor Blue
docker-compose ps

# Mostrar información de acceso
Write-Host ""
Write-Host "🌐 URLs de acceso:" -ForegroundColor Green
Write-Host "   📊 Node-RED Dashboard: http://localhost:1880/ui" -ForegroundColor Cyan
Write-Host "   ⚙️  Node-RED Editor: http://localhost:1880" -ForegroundColor Cyan
Write-Host "      Usuario: admin | Contraseña: admin123" -ForegroundColor White
Write-Host ""
Write-Host "   📡 MQTT Broker: localhost:1883" -ForegroundColor Cyan
Write-Host "   🌐 MQTT WebSocket: localhost:9001" -ForegroundColor Cyan

if ($option -eq "2") {
    Write-Host ""
    Write-Host "   📈 Grafana: http://localhost:3000" -ForegroundColor Cyan
    Write-Host "      Usuario: admin | Contraseña: admin123" -ForegroundColor White
    Write-Host "   📊 InfluxDB: http://localhost:8086" -ForegroundColor Cyan
    Write-Host "      Usuario: admin | Contraseña: admin123456" -ForegroundColor White
}

Write-Host ""
Write-Host "📝 Para ver los logs en tiempo real:" -ForegroundColor Yellow
Write-Host "   docker-compose logs -f" -ForegroundColor White
Write-Host ""
Write-Host "🛑 Para detener los servicios:" -ForegroundColor Yellow  
Write-Host "   .\scripts\stop.ps1" -ForegroundColor White
Write-Host ""
Write-Host "✅ ¡Proyecto iniciado correctamente!" -ForegroundColor Green
Write-Host "   Configura tu ESP32 con la IP de este servidor y disfruta! 🎉" -ForegroundColor Magenta

# Abrir dashboard en navegador (opcional)
$openBrowser = Read-Host "¿Abrir Node-RED Dashboard en el navegador? (y/N)"
if ($openBrowser -eq "y" -or $openBrowser -eq "Y") {
    Start-Process "http://localhost:1880/ui"
}