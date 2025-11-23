/**
 * Configuración simple de Node-RED sin autenticación
 * Para desarrollo y pruebas
 */

module.exports = {
    // Puerto del servidor HTTP
    uiPort: process.env.PORT || 1880,

    // Host de escucha
    uiHost: "0.0.0.0",

    // Configuración de logs
    logging: {
        console: {
            level: "info",
            metrics: false,
            audit: false
        }
    },

    // Directorio de usuario
    userDir: '/data',

    // Archivo de flows
    flowFile: 'flows.json',

    // Sin autenticación (para desarrollo)
    adminAuth: false,

    // Configuración del editor
    editorTheme: {
        projects: {
            enabled: false
        },
        palette: {
            editable: true
        },
        header: {
            title: "IoT Dashboard - ESP32 SHT31"
        }
    },

    // Configuración del dashboard
    ui: {
        path: "ui"
    },

    // Configuración de contexto
    contextStorage: {
        default: {
            module: "localfilesystem"
        }
    },

    // Funciones globales disponibles
    functionGlobalContext: {
        
    }
};