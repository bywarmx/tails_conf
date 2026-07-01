#!/usr/bin/env bash

# ==============================================================================
# Script: setup_tailscale.sh
# Descripción: Automatiza la instalación de Tailscale y registra el dispositivo
#              con una identidad única en tu red utilizando tu Auth Key.
# ==============================================================================

# Colores y Formatos para una salida profesional
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[1;33m'
export BLUE='\033[0;34m'
export CYAN='\033[0;36m'
export BOLD='\033[1m'
export NC='\033[0m' # Sin color

# Clave de autenticación reutilizable preconfigurada
AUTH_KEY="tskey-auth-kfJ73VwUYW11CNTRL-eZDPBnGXkKCvRqBHaACSKCBnMRTAtwdh"

# Limpiar pantalla para presentación limpia
clear

echo -e "${CYAN}${BOLD}======================================================================${NC}"
echo -e "${CYAN}${BOLD}              INSTALADOR Y REGISTRO AUTOMÁTICO DE TAILSCALE           ${NC}"
echo -e "${CYAN}${BOLD}======================================================================${NC}"
echo ""

# Validar que el script se ejecute como root/sudo
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}${BOLD}[ERROR]${NC} Este script requiere privilegios de superusuario (root)."
    echo -e "        Por favor, ejecútalo como: ${CYAN}sudo $0${NC}"
    exit 1
fi

echo -e "${BLUE}[1/4]${NC} Verificando herramientas del sistema..."
for dep in curl systemctl; do
    if ! command -v "$dep" &> /dev/null; then
        echo -e "${YELLOW}[INFO]${NC} Instalando dependencia faltante: $dep..."
        if command -v apt-get &> /dev/null; then
            apt-get update -y && apt-get install -y "$dep"
        elif command -v dnf &> /dev/null; then
            dnf install -y "$dep"
        elif command -v pacman &> /dev/null; then
            pacman -S --noconfirm "$dep"
        else
            echo -e "${RED}${BOLD}[ERROR]${NC} No se pudo instalar '$dep' automáticamente."
            exit 1
        fi
    fi
done
echo -e "${GREEN}[OK]${NC} Dependencias verificadas."

echo -e "\n${BLUE}[2/4]${NC} Instalando Tailscale..."
if ! command -v tailscale &> /dev/null; then
    echo -e "${YELLOW}[INFO]${NC} Descargando e instalando mediante el script oficial..."
    curl -fsSL https://tailscale.com/install.sh | sh
    if [ $? -ne 0 ]; then
        echo -e "${RED}${BOLD}[ERROR]${NC} Falló la instalación de Tailscale."
        exit 1
    fi
    echo -e "${GREEN}[OK]${NC} Tailscale instalado correctamente."
else
    echo -e "${GREEN}[OK]${NC} Tailscale ya se encuentra instalado."
fi

echo -e "\n${BLUE}[3/4]${NC} Activando y programando servicio daemon en el arranque..."
systemctl daemon-reload
systemctl enable tailscaled.service
systemctl start tailscaled.service

if systemctl is-active --quiet tailscaled.service; then
    echo -e "${GREEN}[OK]${NC} Servicio tailscaled en ejecución y programado en el arranque."
else
    echo -e "${RED}${BOLD}[ERROR]${NC} No se pudo iniciar tailscaled."
    exit 1
fi

echo -e "\n${BLUE}[4/4]${NC} Autenticando con tu cuenta de Tailscale..."
if [ -n "$AUTH_KEY" ] && [[ "$AUTH_KEY" != tskey-auth-* ]]; then
    echo -e "${YELLOW}[INFO]${NC} Autenticando usando la Auth Key proporcionada..."
    tailscale up --authkey="$AUTH_KEY" --accept-dns=true --accept-routes=true
else
    echo -e "${YELLOW}[INFO]${NC} No se detectó Auth Key. Iniciando autenticación interactiva mediante URL..."
    echo -e "${CYAN}${BOLD}[ATENCIÓN]${NC} Si es la primera vez, copia y abre la URL que aparecerá abajo en tu navegador:"
    tailscale up --accept-dns=true --accept-routes=true
fi

if [ $? -ne 0 ]; then
    echo -e "${RED}${BOLD}[ERROR]${NC} Falló el comando de autenticación de Tailscale."
    exit 1
fi
echo -e "${GREEN}[OK]${NC} Dispositivo registrado y en línea en tu Tailnet."

echo -e "\n${CYAN}${BOLD}======================================================================${NC}"
echo -e "${CYAN}${BOLD}                       ESTADO DEL NUEVO NODO REGISTRADO               ${NC}"
echo -e "${CYAN}${BOLD}======================================================================${NC}"

# Obtener información del nuevo nodo
IP_V4=$(tailscale ip -4)
IP_V6=$(tailscale ip -6)
STATUS_INFO=$(tailscale status | head -n 5)

echo -e "${BOLD}Nombre del Host:${NC}  $(hostname)"
echo -e "${BOLD}Dirección IPv4:${NC}   ${GREEN}${IP_V4}${NC}"
echo -e "${BOLD}Dirección IPv6:${NC}   ${GREEN}${IP_V6}${NC}"
echo -e "${BOLD}Estado de peers:${NC}"
echo -e "${CYAN}${STATUS_INFO}${NC}"
echo -e "${CYAN}${BOLD}======================================================================${NC}"
echo -e "${GREEN}${BOLD}[PROCESO COMPLETADO exitosamente]${NC}"
