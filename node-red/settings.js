/**
 * Configuración de Node-RED para proyecto IoT
 * ESP32 + SHT31 + MQTT + Dashboard
 */

module.exports = {
    // Puerto del servidor HTTP
    uiPort: process.env.PORT || 1880,

    // Host de escucha (0.0.0.0 para Docker)
    uiHost: "0.0.0.0",

    // Configuración de logs
    logging: {
        console: {
            level: "info",
            metrics: false,
            audit: false
        }
    },

    // Exportar las funciones del contexto
    exportGlobalContextKeys: false,

    // Configuración del editor
    editorTheme: {
        projects: {
            enabled: false
        },
        palette: {
            editable: true
        },
        tours: false,
        header: {
            title: "IoT Dashboard - ESP32 SHT31",
            image: "/absolute/path/to/your/logo.png", // Opcional
            url: "about:blank"
        },
        deployButton: {
            type: "simple",
            icon: "/absolute/path/to/your/icon.png" // Opcional
        },
        menu: {
            "menu-item-import-library": false,
            "menu-item-export-library": false,
            "menu-item-keyboard-shortcuts": false,
            "menu-item-help": {
                label: "Node-RED website",
                url: "http://nodered.org/docs"
            }
        }
    },

    // Funciones disponibles globalmente
    functionGlobalContext: {
        // os: require('os'),
        // util: require('util'),
        // Buffer: Buffer,
    },

    // Timeout para deploy (30 segundos)
    deployTimeout: 30000,

    // Configuración de seguridad
    adminAuth: {
        type: "credentials",
        users: [{
            username: "admin",
            password: "$2b$08$zZWtXTja0fB1pzD4sHCMyOCMYz2Z6dNbM6tl8sJogENOMcxWV9DN.", // password: admin123
            permissions: "*"
        }]
    },

    // Configuración HTTPS (comentado por defecto)
    /*
    https: {
        key: require("fs").readFileSync('privatekey.pem'),
        cert: require("fs").readFileSync('certificate.pem')
    },
    */

    // Configuración del dashboard
    ui: {
        path: "ui",
        middleware: function(req, res, next) {
            // Middleware personalizado si es necesario
            next();
        }
    },

    // Directorio de datos de usuario
    userDir: '/data',

    // Directorio de flows
    flowFile: 'flows.json',

    // Credenciales cifradas
    credentialSecret: process.env.NODE_RED_CREDENTIAL_SECRET || "mi-clave-secreta-esp32-iot",

    // Configuración de contexto persistente
    contextStorage: {
        default: {
            module: "localfilesystem"
        }
    },

    // Configuración de depuración
    debugMaxLength: 1000,

    // Configuración de nodos de función
    functionExternalModules: true,

    // Configuración de límites
    runtimeState: {
        enabled: false,
        ui: false
    },

    // Configuración del dashboard UI
    dashboardUI: {
        path: "ui",
        middleware: function(req, res, next) {
            next();
        }
    }
};