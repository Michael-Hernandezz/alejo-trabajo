#include <WiFi.h>
#include <PubSubClient.h>
#include <Wire.h>
#include "Adafruit_SHT31.h"

// ============================================
//   CONSTANTES DE CONFIGURACIÓN
// ============================================
// Configuración WiFi - CAMBIA ESTOS VALORES POR LOS TUYOS
const char* ssid = "FamiliaLopez";           // Cambia por tu red WiFi
const char* password = "Lun4t1c4";    // Cambia por tu contraseña WiFi

// Configuración MQTT
const char* mqtt_server = "192.168.18.8";     // IP del servidor MQTT (tu PC)
const int mqtt_port = 1883;                  // Puerto MQTT estándar
const char* mqtt_user = "";                  // Usuario MQTT (opcional)
const char* mqtt_password = "";              // Contraseña MQTT (opcional)
const char* client_id = "ESP32_SHT31";       // ID único del cliente

// Tópicos MQTT
const char* topic_temperatura = "sensor/temperatura";
const char* topic_humedad = "sensor/humedad";
const char* topic_status = "sensor/status";

// Configuración del sensor
const int SDA_PIN = 8;                       // Pin SDA para I2C
const int SCL_PIN = 9;                       // Pin SCL para I2C
const unsigned long INTERVALO_LECTURA = 5000; // Intervalo entre lecturas (ms)

// Variables globales
unsigned long ultima_lectura = 0;
bool sensor_disponible = false;

Adafruit_SHT31 sht31 = Adafruit_SHT31();
WiFiClient espClient;
PubSubClient client(espClient);

// ============================================
//   CONEXIÓN WIFI
// ============================================
void setup_wifi() {
  Serial.println();
  Serial.print("Conectando a: ");
  Serial.println(ssid);

  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);

  int intentos = 0;
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");

    intentos++;
    if (intentos > 20) {
      Serial.println("\n❌ No se pudo conectar al WiFi (¿es 5 GHz?).");
      return;
    }
  }

  Serial.println("\n✔ WiFi conectado");
  Serial.print("IP: ");
  Serial.println(WiFi.localIP());
  Serial.print("Señal: ");
  Serial.print(WiFi.RSSI());
  Serial.println(" dBm");
}

// ============================================
//   MQTT
// ============================================
void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Mensaje recibido [");
  Serial.print(topic);
  Serial.print("]: ");
  
  String message;
  for (int i = 0; i < length; i++) {
    message += (char)payload[i];
  }
  Serial.println(message);
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Conectando a MQTT...");
    
    // Intenta conectar
    bool connected = false;
    if (strlen(mqtt_user) > 0) {
      connected = client.connect(client_id, mqtt_user, mqtt_password);
    } else {
      connected = client.connect(client_id);
    }
    
    if (connected) {
      Serial.println("✔ conectado!");
      
      // Envía mensaje de estado
      client.publish(topic_status, "online", true);
      
      // Suscribirse a tópicos si es necesario
      // client.subscribe("sensor/commands");
      
    } else {
      Serial.print("❌ error: ");
      Serial.println(client.state());
      delay(2000);
    }
  }
}

bool publicar_datos(const char* topic, float valor) {
  if (!client.connected()) {
    return false;
  }
  
  String mensaje = String(valor, 2);
  bool resultado = client.publish(topic, mensaje.c_str());
  
  if (resultado) {
    Serial.print("✔ Publicado [");
    Serial.print(topic);
    Serial.print("]: ");
    Serial.println(mensaje);
  } else {
    Serial.print("❌ Error publicando [");
    Serial.print(topic);
    Serial.println("]");
  }
  
  return resultado;
}

// ============================================
//   SENSOR SHT31
// ============================================
bool inicializar_sensor() {
  Wire.begin(SDA_PIN, SCL_PIN);
  
  if (!sht31.begin(0x45)) {
    Serial.println("❌ Sensor SHT31 no encontrado en 0x45");
    
    // Intenta con la dirección alternativa
    if (!sht31.begin(0x44)) {
      Serial.println("❌ Sensor SHT31 no encontrado en 0x44");
      return false;
    }
  }
  
  Serial.println("✔ Sensor SHT31 inicializado correctamente");
  return true;
}

void leer_y_enviar_datos() {
  if (!sensor_disponible) {
    Serial.println("⚠ Sensor no disponible");
    return;
  }
  
  float temp = sht31.readTemperature();
  float hum = sht31.readHumidity();
  
  // Verificar si las lecturas son válidas
  if (isnan(temp) || isnan(hum)) {
    Serial.println("❌ Error leyendo sensor SHT31");
    
    // Reintentar inicialización del sensor
    sensor_disponible = inicializar_sensor();
    return;
  }
  
  // Verificar rangos razonables
  if (temp < -40 || temp > 85 || hum < 0 || hum > 100) {
    Serial.println("❌ Lecturas fuera de rango");
    return;
  }
  
  Serial.println("=== LECTURAS DEL SENSOR ===");
  Serial.print("Temperatura: ");
  Serial.print(temp);
  Serial.println(" °C");
  Serial.print("Humedad: ");
  Serial.print(hum);
  Serial.println(" %");
  
  // Enviar datos por MQTT
  if (client.connected()) {
    publicar_datos(topic_temperatura, temp);
    publicar_datos(topic_humedad, hum);
  } else {
    Serial.println("⚠ MQTT desconectado, datos no enviados");
  }
  
  Serial.println("============================");
}

// ============================================
//   SETUP
// ============================================
void setup() {
  Serial.begin(115200);
  delay(2000);
  
  Serial.println("================================");
  Serial.println("    ESP32 + SHT31 + MQTT");
  Serial.println("================================");
  
  // Inicializar sensor
  Serial.println("Inicializando sensor SHT31...");
  sensor_disponible = inicializar_sensor();
  
  // Conectar WiFi
  setup_wifi();
  
  // Configurar MQTT
  if (WiFi.status() == WL_CONNECTED) {
    client.setServer(mqtt_server, mqtt_port);
    client.setCallback(callback);
    Serial.print("Servidor MQTT configurado: ");
    Serial.print(mqtt_server);
    Serial.print(":");
    Serial.println(mqtt_port);
  }
  
  Serial.println("================================");
  Serial.println("Setup completado - Iniciando loop");
  Serial.println("================================");
}

// ============================================
//   LOOP PRINCIPAL
// ============================================
void loop() {
  // Verificar conexión WiFi
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("❌ WiFi desconectado, reintentando...");
    setup_wifi();
    delay(1000);
    return;
  }
  
  // Mantener conexión MQTT
  if (!client.connected()) {
    reconnect();
  }
  client.loop();
  
  // Leer sensor según intervalo configurado
  unsigned long ahora = millis();
  if (ahora - ultima_lectura >= INTERVALO_LECTURA) {
    leer_y_enviar_datos();
    ultima_lectura = ahora;
  }
  
  // Pequeña pausa para evitar sobrecarga
  delay(100);
}