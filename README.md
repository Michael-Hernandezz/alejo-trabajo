# 🌡️ Proyecto IoT: ESP32 + SHT31 + Node-RED + MQTT

Sistema completo de monitoreo de temperatura y humedad con ESP32, sensor SHT31, dashboard Node-RED y broker MQTT Mosquitto, todo containerizado con Docker para fácil deployment en la nube.

## 📋 Tabla de Contenidos

- [Características](#-características)
- [Arquitectura](#-arquitectura)
- [Requisitos](#-requisitos)
- [Instalación Local](#-instalación-local)
- [Configuración ESP32](#-configuración-esp32)
- [Deployment en la Nube](#-deployment-en-la-nube)
- [Uso](#-uso)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Troubleshooting](#-troubleshooting)
- [Contribuir](#-contribuir)

## ✨ Características

- 🌡️ **Sensor SHT31**: Lectura precisa de temperatura y humedad
- 📡 **MQTT**: Comunicación eficiente vía protocolo MQTT
- 📊 **Dashboard Node-RED**: Visualización en tiempo real con gráficos y gauges
- 🐳 **Docker**: Deployment fácil y consistente
- ☁️ **Cloud Ready**: Listo para desplegar en AWS, Google Cloud, Azure
- 🔒 **Seguridad**: Configuración básica de autenticación MQTT
- 📈 **Escalable**: Soporte opcional para InfluxDB y Grafana

## 🏗️ Arquitectura

```
ESP32 + SHT31 ──MQTT──> Mosquitto Broker ──> Node-RED Dashboard
                              │
                              └──> InfluxDB ──> Grafana (Opcional)
```

## 📋 Requisitos

### Hardware
- ESP32 (cualquier variante)
- Sensor SHT31 (Adafruit o compatible)
- Cables de conexión
- Resistencias pull-up 4.7kΩ (si no están integradas)

### Software
- Arduino IDE o PlatformIO
- Docker y Docker Compose
- Git (opcional)

### Librerías Arduino
- `WiFi.h` (incluida con ESP32)
- `PubSubClient.h` (MQTT client)
- `Wire.h` (comunicación I2C)
- `Adafruit_SHT31.h` (sensor SHT31)

## 🚀 Instalación Local

### 1. Clonar el repositorio

```bash
git clone https://github.com/tuusuario/esp32-sht31-mqtt-dashboard.git
cd esp32-sht31-mqtt-dashboard
```

### 2. Configurar variables de entorno

```bash
# Copiar el archivo de ejemplo
cp .env.example .env

# Editar las variables según tus necesidades
nano .env
```

### 3. Construir y ejecutar con Docker

```bash
# Solo Node-RED y Mosquitto (básico)
docker-compose up -d

# Con InfluxDB y Grafana (completo)
docker-compose --profile full up -d
```

### 4. Verificar servicios

```bash
# Ver estado de los contenedores
docker-compose ps

# Ver logs
docker-compose logs nodered
docker-compose logs mosquitto
```

## 🔧 Configuración ESP32

### 1. Conexiones Hardware

```
ESP32        SHT31
------       -----
3.3V   ──>   VIN
GND    ──>   GND
GPIO8  ──>   SDA
GPIO9  ──>   SCL
```

### 2. Configuración Software

1. Abrir `esp32_sht31_complete.ino` en Arduino IDE
2. Instalar las librerías necesarias:
   - Adafruit SHT31 Library
   - PubSubClient

3. Modificar las constantes en el código:

```cpp
// Configuración WiFi
const char* ssid = "TU_WIFI_SSID";
const char* password = "TU_WIFI_PASSWORD";

// Configuración MQTT
const char* mqtt_server = "IP_DE_TU_SERVIDOR";  // IP donde corre Docker
```

4. Compilar y subir el código al ESP32

### 3. Verificar funcionamiento

- Abrir Serial Monitor (115200 baud)
- Verificar conexión WiFi y MQTT
- Observar datos de temperatura y humedad

## ☁️ Deployment en la Nube

### AWS EC2

1. **Crear instancia EC2**:
   ```bash
   # Conectar a la instancia
   ssh -i "tu-clave.pem" ubuntu@tu-ip-publica
   
   # Instalar Docker
   sudo apt update
   sudo apt install docker.io docker-compose -y
   sudo usermod -aG docker $USER
   ```

2. **Subir proyecto**:
   ```bash
   # Clonar repositorio
   git clone https://github.com/tuusuario/esp32-sht31-mqtt-dashboard.git
   cd esp32-sht31-mqtt-dashboard
   
   # Configurar variables
   cp .env.example .env
   nano .env
   ```

3. **Configurar Security Groups**:
   - Puerto 1880 (Node-RED)
   - Puerto 1883 (MQTT)
   - Puerto 22 (SSH)

4. **Ejecutar**:
   ```bash
   docker-compose up -d
   ```

### Google Cloud Platform

1. **Crear VM**:
   ```bash
   gcloud compute instances create iot-dashboard \
     --image-family=ubuntu-2004-lts \
     --image-project=ubuntu-os-cloud \
     --machine-type=e2-medium \
     --tags=http-server,mqtt-server
   ```

2. **Configurar Firewall**:
   ```bash
   gcloud compute firewall-rules create allow-node-red \
     --allow tcp:1880 \
     --source-ranges 0.0.0.0/0 \
     --target-tags http-server
   
   gcloud compute firewall-rules create allow-mqtt \
     --allow tcp:1883 \
     --source-ranges 0.0.0.0/0 \
     --target-tags mqtt-server
   ```

### Azure Container Instances

1. **Crear Resource Group**:
   ```bash
   az group create --name iot-dashboard-rg --location eastus
   ```

2. **Deploy con Container Instances**:
   ```bash
   az container create \
     --resource-group iot-dashboard-rg \
     --name iot-dashboard \
     --image tu-registry/iot-dashboard:latest \
     --ports 1880 1883 \
     --dns-name-label iot-dashboard-unique
   ```

## 📱 Uso

### Acceder al Dashboard

1. **Node-RED Dashboard**: `http://tu-ip:1880/ui`
   - Usuario: `admin`
   - Contraseña: `admin123`

2. **Node-RED Editor**: `http://tu-ip:1880`
   - Para modificar flows y configuración

3. **Grafana** (si está habilitado): `http://tu-ip:3000`
   - Usuario: `admin`
   - Contraseña: `admin123`

### Funcionalidades del Dashboard

- 📊 **Gauges en tiempo real**: Temperatura y humedad actuales
- 📈 **Gráficos históricos**: Tendencias de los últimos datos
- 🔔 **Alertas**: Notificaciones por valores fuera de rango
- 📱 **Responsive**: Compatible con móviles y tablets

### MQTT Topics

- `sensor/temperatura`: Datos de temperatura (°C)
- `sensor/humedad`: Datos de humedad (%)
- `sensor/status`: Estado del dispositivo

## 📁 Estructura del Proyecto

```
.
├── README.md                   # Este archivo
├── docker-compose.yml          # Orquestación de servicios
├── .env.example               # Variables de entorno de ejemplo
├── esp32_sht31_complete.ino   # Código del ESP32
│
├── node-red/                  # Configuración Node-RED
│   ├── Dockerfile
│   ├── package.json
│   ├── settings.js
│   └── flows.json
│
├── mosquitto/                 # Configuración Mosquitto MQTT
│   ├── Dockerfile
│   ├── mosquitto.conf
│   ├── passwd
│   └── acl
│
├── grafana/                   # Configuración Grafana (opcional)
│   └── provisioning/
│
└── scripts/                   # Scripts de utilidad
    ├── start.sh
    ├── stop.sh
    └── backup.sh
```

## 🛠️ Troubleshooting

### Problemas comunes ESP32

**ESP32 no conecta a WiFi:**
```cpp
// Verificar en Serial Monitor
// Asegúrate que la red no sea 5GHz
// Verificar credenciales WiFi
```

**Sensor SHT31 no responde:**
```cpp
// Verificar conexiones I2C
// Probar direcciones 0x44 y 0x45
// Verificar alimentación 3.3V
```

**MQTT no conecta:**
```cpp
// Verificar IP del servidor
// Verificar puerto 1883 abierto
// Revisar firewall
```

### Problemas comunes Docker

**Contenedores no inician:**
```bash
# Ver logs detallados
docker-compose logs -f

# Verificar puertos en uso
netstat -tulpn | grep :1880
netstat -tulpn | grep :1883
```

**Permisos de volúmenes:**
```bash
# Dar permisos a volúmenes
sudo chown -R 1001:1001 ./node-red
sudo chown -R 1883:1883 ./mosquitto
```

### Comandos útiles

```bash
# Reiniciar servicios
docker-compose restart

# Ver recursos utilizados
docker stats

# Limpiar sistema
docker system prune -a

# Backup de datos
docker run --rm -v iot-esp32-sht31_nodered_data:/data -v $(pwd):/backup alpine tar czf /backup/nodered-backup.tar.gz -C /data .
```

## 🤝 Contribuir

1. Fork el proyecto
2. Crear rama feature (`git checkout -b feature/AmazingFeature`)
3. Commit cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abrir Pull Request

## 📜 Licencia

Distribuido bajo la Licencia MIT. Ver `LICENSE` para más información.

## 👥 Autores

- **Tu Nombre** - *Desarrollo inicial* - [@tuusuario](https://github.com/tuusuario)

## 🙏 Agradecimientos

- [Adafruit](https://www.adafruit.com/) por las librerías del SHT31
- [Node-RED](https://nodered.org/) por la plataforma de dashboard
- [Eclipse Mosquitto](https://mosquitto.org/) por el broker MQTT
- Comunidad ESP32 por el soporte y documentación

---

## 📞 Soporte

Si tienes preguntas o problemas:

1. Revisar la sección [Troubleshooting](#-troubleshooting)
2. Buscar en [Issues](https://github.com/tuusuario/esp32-sht31-mqtt-dashboard/issues)
3. Crear un nuevo Issue con detalles del problema
4. Contactar por email: tu.email@ejemplo.com

**¿Te gusta el proyecto? ¡Dale una ⭐ en GitHub!**