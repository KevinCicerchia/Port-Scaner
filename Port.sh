#!/bin/bash

# Colores
GREEN="\e[32m"
RED="\e[31m"
YELLOW="\e[33m"
CYAN="\e[36m"
RESET="\e[0m"

# Solicitar al usuario el dominio o IP
read -p "Ingrese el dominio o IP a testear: " TARGET

if [ -z "$TARGET" ]; then
  echo -e "${RED}❌ No ingresaste ningún valor. Abortando.${RESET}"
  exit 1
fi

# Archivo de log con timestamp
LOGFILE="protocolo_test_$(date +'%Y%m%d_%H%M%S').log"

# Protocolos y puertos estándar
declare -A protocols
protocols=( ["http"]=80 ["https"]=443 ["ftp"]=21 ["sftp"]=22 )

# Puertos adicionales a testear
extra_ports=(8080 3220 8443 3306 5432)

echo -e "${CYAN}Probando protocolos y puertos para: $TARGET${RESET}"
echo "----------------------------------" | tee -a "$LOGFILE"

# Testeo de protocolos estándar
for proto in "${!protocols[@]}"; do
  port=${protocols[$proto]}
  echo -ne "${YELLOW}Probando $proto://$TARGET (puerto $port) ... ${RESET}"

  if timeout 3 bash -c "echo > /dev/tcp/$TARGET/$port" 2>/dev/null; then
    port_status="${GREEN}🟢 Puerto $port abierto${RESET}"
    port_log="🟢 Puerto $port abierto"
  else
    port_status="${RED}🔴 Puerto $port cerrado${RESET}"
    port_log="🔴 Puerto $port cerrado"
  fi

  case $proto in
    http|https)
      if curl --silent --head --max-time 5 "$proto://$TARGET" | grep -q "HTTP/"; then
        result="${GREEN}✅ Disponible${RESET}"
        log_result="✅ Disponible"
      else
        result="${RED}❌ No responde${RESET}"
        log_result="❌ No responde"
      fi
      ;;
    ftp)
      if curl --silent --head --max-time 5 "ftp://$TARGET" | grep -q "220"; then
        result="${GREEN}✅ Disponible${RESET}"
        log_result="✅ Disponible"
      else
        result="${RED}❌ No responde${RESET}"
        log_result="❌ No responde"
      fi
      ;;
    sftp)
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

  echo -e "$result - $port_status"
  echo "$proto://$TARGET $log_result - $port_log" >> "$LOGFILE"
done

# Testeo de puertos adicionales
echo -e "\n${CYAN}Probando puertos adicionales...${RESET}" | tee -a "$LOGFILE"
for port in "${extra_ports[@]}"; do
  echo -ne "${YELLOW}Probando puerto $port ... ${RESET}"
  if timeout 3 bash -c "echo > /dev/tcp/$TARGET/$port" 2>/dev/null; then
    echo -e "${GREEN}🟢 Abierto${RESET}"
    echo "Puerto $port 🟢 Abierto" >> "$LOGFILE"
  else
    echo -e "${RED}🔴 Cerrado${RESET}"
    echo "Puerto $port 🔴 Cerrado" >> "$LOGFILE"
  fi
done

echo -e "\n${CYAN}Resultados guardados en: ${LOGFILE}${RESET}"