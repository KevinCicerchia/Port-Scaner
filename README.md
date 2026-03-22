# Port Scanner - Script de Escaneo de Puertos y Protocolos

## 📋 Descripción

**Port.sh** es un script de Bash diseñado para realizar un escaneo rápido y eficiente de puertos y protocolos en un dominio o dirección IP específica. El script verifica la disponibilidad de protocolos estándar (HTTP, HTTPS, FTP, SFTP) y puertos adicionales comúnmente utilizados.

## 🎯 Funcionalidades

- **Escaneo de Protocolos Estándar**: Verifica HTTP (80), HTTPS (443), FTP (21) y SFTP (22)
- **Escaneo de Puertos Adicionales**: Prueba puertos como 8080, 3220, 8443, 3306, 5432
- **Validación de Conectividad**: Verifica si los puertos están abiertos y si responden
- **Detección de Protocolos**: Identifica si cada protocolo está disponible
- **Registro de Resultados**: Genera un archivo de log con timestamp automático
- **Interfaz Colorida**: Utiliza colores en la terminal para una mejor legibilidad
- **Salida Dual**: Muestra resultados en pantalla y los guarda en un archivo log

## 📊 Cómo Funciona

### Flujo de Ejecución

1. **Solicita el objetivo**: Pide al usuario que ingrese un dominio o IP
2. **Crea archivo de log**: Genera un archivo log con fecha y hora
3. **Prueba protocolos estándar**: 
   - Abre conexión TCP a cada puerto
   - Valida la respuesta del protocolo (HTTP headers, FTP respuesta, etc.)
4. **Prueba puertos adicionales**: Verifica si están abiertos
5. **Genera reporte**: Almacena todos los resultados en el archivo log

### Protocolos Probados

| Protocolo | Puerto | Descripción |
|-----------|--------|-------------|
| HTTP | 80 | Protocolo web no cifrado |
| HTTPS | 443 | Protocolo web cifrado (SSL/TLS) |
| FTP | 21 | Protocolo de transferencia de archivos |
| SFTP | 22 | Protocolo seguro de transferencia de archivos |

### Puertos Adicionales

- **8080** - HTTP alternativo
- **3220** - Puerto custom
- **8443** - HTTPS alternativo
- **3306** - MySQL
- **5432** - PostgreSQL

## 🚀 Requisitos

- **Sistema Operativo**: Linux/Unix o macOS
- **Shell**: Bash 3.0+
- **Herramientas Necesarias**:
  - `timeout` - Para limitar tiempo de conexión
  - `curl` - Para validar protocolos HTTP/FTP
  - `sftp` - Para pruebas SFTP
  - `nc` o `/dev/tcp` - Para pruebas de conectividad TCP

```bash
# En Ubuntu/Debian
sudo apt-get install curl openssh-client

# En macOS
brew install curl openssh
```

## 📦 Instalación

1. Clona o descarga el repositorio:
```bash
git clone https://github.com/KevinCicerchia/Port-Scanner.git
cd Port-Scanner
```

2. Dale permisos de ejecución al script:
```bash
chmod +x Port.sh
```

## 🎮 Uso

### Ejecución Básica

```bash
./Port.sh
```

El script te pedirá que ingreses el dominio o IP:
```
Ingrese el dominio o IP a testear: example.com
```

### Ejemplo de Salida

```
Probando protocolos y puertos para: example.com
----------------------------------
Probando http://example.com (puerto 80) ... ✅ Disponible - 🟢 Puerto 80 abierto
Probando https://example.com (puerto 443) ... ✅ Disponible - 🟢 Puerto 443 abierto
Probando ftp://example.com (puerto 21) ... ❌ No responde - 🔴 Puerto 21 cerrado
Probando sftp://example.com (puerto 22) ... ❌ No responde o requiere autenticación - 🔴 Puerto 22 cerrado

Probando puertos adicionales...
Probando puerto 8080 ... 🔴 Cerrado
Probando puerto 3220 ... 🔴 Cerrado
Probando puerto 8443 ... 🟢 Abierto
Probando puerto 3306 ... 🔴 Cerrado
Probando puerto 5432 ... 🔴 Cerrado

Resultados guardados en: protocolo_test_20251003_152000.log
```

## 📝 Interpretación de Resultados

### Símbolos Utilizados

- **🟢 Abierto** - Puerto responde a conexiones
- **🔴 Cerrado** - Puerto no responde o está cerrado
- **✅ Disponible** - Protocolo responde correctamente
- **❌ No responde** - Protocolo no disponible o sin respuesta
- **⚠️ Protocolo no soportado** - Protocolo no implementado en el script

### Archivos Log

Los resultados se guardan automáticamente en archivos con formato:
```
protocolo_test_YYYYMMDD_HHMMSS.log
```

Ejemplo:
```
protocolo_test_20251003_152000.log
protocolo_test_20251003_152312.log
```

## 🔧 Personalización

### Agregar Más Puertos

Edita la sección `extra_ports` en el script:

```bash
extra_ports=(8080 3220 8443 3306 5432 9000 27017)  # Añade 9000 y 27017
```

### Agregar Nuevos Protocolos

Modifica el array `protocols` y añade un caso en la estructura `case`:

```bash
protocols=( ["http"]=80 ["https"]=443 ["ftp"]=21 ["sftp"]=22 ["telnet"]=23 )

# Y en la estructura case:
telnet)
  # Aquí va la lógica para telnet
  ;;
```

### Ajustar Timeouts

Modifica los valores de `timeout 3` o `--max-time 5` para cambiar tiempos de espera (en segundos).

## ⏱️ Tiempos de Ejecución

- Tiempo por protocolo estándar: ~5 segundos
- Tiempo por puerto adicional: ~3 segundos
- Tiempo total estimado: 30-45 segundos (dependiendo del objetivo)

## 🐛 Solución de Problemas

### Error: "comando no encontrado"

Asegúrate de tener permisos de ejecución:
```bash
chmod +x Port.sh
```

### Error: "curl: command not found"

Instala curl:
```bash
sudo apt-get install curl        # Ubuntu/Debian
brew install curl                 # macOS
```

### Conexión Rechazada

- Verifica que el dominio/IP sea correcto
- Asegúrate de tener conexión a internet
- El firewall puede estar bloqueando las conexiones

### Script muy lento

Reduce los valores de timeout en el script para acelerar las pruebas fallidas.

## 📄 Archivos del Proyecto

```
Port-Scanner/
├── Port.sh                          # Script principal de escaneo
├── README.md                        # Este archivo
├── protocolo_test_20251003_152000.log  # Archivo log de ejemplo
└── protocolo_test_20251003_152312.log  # Archivo log de ejemplo
```

## 📖 Conceptos Técnicos

### /dev/tcp

El script utiliza `/dev/tcp` para verificar conectividad TCP:
```bash
echo > /dev/tcp/$TARGET/$port
```

Esta es una característica del Bash que abre una conexión TCP sin necesitar herramientas adicionales.

### Timeout

El comando `timeout` previene que el script se cuelgue esperando indefinidamente:
```bash
timeout 3 bash -c "echo > /dev/tcp/$TARGET/$port"
```

### Curl para Validación de Protocolos

- **HTTP/HTTPS**: Verifica que la respuesta contenga "HTTP/"
- **FTP**: Verifica que la respuesta contenga código "220"
- **SFTP**: Intenta conectar y verifica prompt "sftp>"

## 🛡️ Consideraciones de Seguridad

⚠️ **Aviso Legal**: Utiliza este script únicamente en sistemas que poseas o tengas autorización para escanear. El escaneo no autorizado de puertos puede ser ilegal.

- Siempre obtén permiso antes de escanear sistemas ajenos
- Respeta las políticas de privacidad y seguridad
- Utiliza responsablemente

## 🚀 Mejoras Futuras

- [ ] Soporte para escaneo de rangos de IP (ej: 192.168.1.1-50)
- [ ] Detección automática de servicios
- [ ] Exportación a JSON/CSV
- [ ] Modo silencioso sin salida en terminal
- [ ] Paralelización de escaneos
- [ ] Integración con bancos de datos de puertos conocidos

## 📞 Autor

**Kevin Cicerchia**

- GitHub: [@KevinCicerchia](https://github.com/KevinCicerchia)
- Repositorio: [Port-Scanner](https://github.com/KevinCicerchia/Port-Scanner)

## 📄 Licencia

Este proyecto se distribuye bajo licencia MIT. Ver detalles de licencia en el repositorio.

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📚 Referencias

- [Bash Scripting Guide](https://www.gnu.org/software/bash/manual/)
- [Curl Documentation](https://curl.se/docs/)
- [TCP/IP Basics](https://en.wikipedia.org/wiki/Internet_protocol_suite)
- [Common Ports List](https://en.wikipedia.org/wiki/List_of_TCP_and_UDP_port_numbers)

---

**Última actualización**: Marzo 2026
