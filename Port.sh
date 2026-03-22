#!/bin/bash

################################################################################
# Port Scanner - Script de Escaneo de Puertos y Protocolos
################################################################################
#
# Descripción:
#   Este script realiza un escaneo exhaustivo de puertos y protocolos en un
#   dominio o dirección IP. Verifica la disponibilidad de protocolos estándar
#   (HTTP, HTTPS, FTP, SFTP) y puertos adicionales de servicios comunes.
#
# Uso:
#   ./Port.sh
#   Luego ingresar el dominio o IP cuando se solicite
#
# Requisitos:
#   - Bash 3.0+
#   - curl (para validación de protocolos HTTP/FTP)
#   - sftp (para pruebas SFTP)
#   - timeout (para limitar tiempo de conexión)
#
# Autor: Kevin Cicerchia
# Versión: 1.0
# Última actualización: Marzo 2026
#
################################################################################

# ============================================================================
# CONFIGURACIÓN DE COLORES
# ============================================================================
# Códigos ANSI para colores en la terminal para una mejor visualización

GREEN="\e[32m"      # Verde - Estado positivo (puerto abierto)
RED="\e[31m"        # Rojo - Estado negativo (puerto cerrado)
YELLOW="\e[33m"     # Amarillo - En progreso
CYAN="\e[36m"       # Cian - Encabezados e información importante
RESET="\e[0m"       # Reset - Vuelve al color predeterminado

# ============================================================================
# ENTRADA DEL USUARIO
# ============================================================================
# Solicita al usuario el dominio o dirección IP a testear

read -p "Ingrese el dominio o IP a testear: " TARGET

# ============================================================================
# VALIDACIÓN DE ENTRADA
# ============================================================================
# Verifica que el usuario haya ingresado un valor

if [ -z "$TARGET" ]; then
  echo -e "${RED}❌ No ingresaste ningún valor. Abortando.${RESET}"
  exit 1
fi

# ============================================================================
# CONFIGURACIÓN DEL ARCHIVO DE LOG
# ============================================================================
# Crea un archivo de log con marca de tiempo única para los resultados
# Formato: protocolo_test_YYYYMMDD_HHMMSS.log

LOGFILE="protocolo_test_$(date +'%Y%m%d_%H%M%S').log"

# ============================================================================
# DEFINICIÓN DE PROTOCOLOS Y PUERTOS ESTÁNDAR
# ============================================================================
# Array asociativo con los protocolos estándar y sus puertos predefinidos
# Formato: ["protocolo"]=puerto

declare -A protocols
protocols=( ["http"]=80 ["https"]=443 ["ftp"]=21 ["sftp"]=22 )

# ============================================================================
# PUERTOS ADICIONALES A TESTEAR
# ============================================================================
# Lista de puertos comúnmente utilizados por servicios específicos
# 8080   - HTTP alternativo
# 3220   - Puerto custom
# 8443   - HTTPS alternativo
# 3306   - MySQL
# 5432   - PostgreSQL

extra_ports=(8080 3220 8443 3306 5432)

# ============================================================================
# INICIO DEL ESCANEO - PROTOCOLOS ESTÁNDAR
# ============================================================================

echo -e "${CYAN}Probando protocolos y puertos para: $TARGET${RESET}"
echo "----------------------------------" | tee -a "$LOGFILE"

# Itera sobre cada protocolo definido
for proto in "${!protocols[@]}"; do
  port=${protocols[$proto]}
  echo -ne "${YELLOW}Probando $proto://$TARGET (puerto $port) ... ${RESET}"

  # =========================================================================
  # PRUEBA DE CONECTIVIDAD TCP
  # =========================================================================
  # Utiliza /dev/tcp de Bash para intentar una conexión TCP
  # timeout 3: Espera máximo 3 segundos antes de abortar
  # 2>/dev/null: Suprime mensajes de error

  if timeout 3 bash -c "echo > /dev/tcp/$TARGET/$port" 2>/dev/null; then
    port_status="${GREEN}🟢 Puerto $port abierto${RESET}"
    port_log="🟢 Puerto $port abierto"
  else
    port_status="${RED}🔴 Puerto $port cerrado${RESET}"
    port_log="🔴 Puerto $port cerrado"
  fi

  # =========================================================================
  # VALIDACIÓN DE PROTOCOLO ESPECÍFICO
  # =========================================================================
  # Cada protocolo tiene su propia lógica de validación

  case $proto in
    http|https)
      # HTTP/HTTPS: Verifica que la respuesta contenga "HTTP/"
      if curl --silent --head --max-time 5 "$proto://$TARGET" | grep -q "HTTP/"; then
        result="${GREEN}✅ Disponible${RESET}"
        log_result="✅ Disponible"
      else
        result="${RED}❌ No responde${RESET}"
        log_result="❌ No responde"
      fi
      ;;
    ftp)
      # FTP: Verifica que la respuesta contenga el código 220 (respuesta de bienvenida)
      if curl --silent --head --max-time 5 "ftp://$TARGET" | grep -q "220"; then
        result="${GREEN}✅ Disponible${RESET}"
        log_result="✅ Disponible"
      else
        result="${RED}❌ No responde${RESET}"
        log_result="❌ No responde"
      fi
      ;;
    sftp)
      # SFTP: Intenta conectar y verifica si obtiene el prompt sftp>
      if timeout 5 sftp -oBatchMode=yes "$TARGET" 2>&1 | grep -q "sftp>"; then
        result="${GREEN}✅ Disponible${RESET}"
        log_result="✅ Disponible"
      else
        result="${RED}❌ No responde o requiere autenticación${RESET}"
        log_result="❌ No responde o requiere autenticación"
      fi
      ;;
    *)
      result="${YELLOW}⚠️ Protocolo no soportado${RESET}"
      log_result="⚠️ Protocolo no soportado"
      ;;
  esac

  # Muestra el resultado en terminal y lo registra en el log
  echo -e "$result - $port_status"
  echo "$proto://$TARGET $log_result - $port_log" >> "$LOGFILE"
done

# ============================================================================
# ESCANEO DE PUERTOS ADICIONALES
# ============================================================================
# Prueba puertos específicos que no tienen protocolo de validación especial

echo -e "\n${CYAN}Probando puertos adicionales...${RESET}" | tee -a "$LOGFILE"
for port in "${extra_ports[@]}"; do
  echo -ne "${YELLOW}Probando puerto $port ... ${RESET}"
  
  # =========================================================================
  # PRUEBA DE CONECTIVIDAD TCP (PUERTOS ADICIONALES)
  # =========================================================================
  # Similar a la prueba anterior, verifica si el puerto responde

  if timeout 3 bash -c "echo > /dev/tcp/$TARGET/$port" 2>/dev/null; then
    echo -e "${GREEN}🟢 Abierto${RESET}"
    echo "Puerto $port 🟢 Abierto" >> "$LOGFILE"
  else
    echo -e "${RED}🔴 Cerrado${RESET}"
    echo "Puerto $port 🔴 Cerrado" >> "$LOGFILE"
  fi
done

# ============================================================================
# FINALIZACIÓN Y RESUMEN
# ============================================================================
# Muestra la ubicación del archivo de log con los resultados

echo -e "\n${CYAN}Resultados guardados en: ${LOGFILE}${RESET}"