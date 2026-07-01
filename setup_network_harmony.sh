#!/usr/bin/env bash

# [bywZero] Script completo de Instalación, Registro y Configuración de Red Armónica.
# Diseñado para Zorin OS / Ubuntu / Debian. Replicado de ThinkCentre-M73.

# Asegurar privilegios de root
if [ "$EUID" -ne 0 ]; then
  echo "Por favor, ejecuta este script como root (sudo ./setup_network_harmony.sh)"
  exit 1
fi

# Detectar codename de Ubuntu base para los repositorios
. /etc/os-release
OS_CODENAME="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
if [ -z "$OS_CODENAME" ]; then
  OS_CODENAME="noble" # Default fallback
fi

echo "=== 1. DETECCIÓN E INSTALACIÓN DE DEPENDENCIAS ==="

# Instalar curl y gnupg si no están presentes
apt-get update -y
apt-get install -y curl gnupg lsb-release

# --- INSTALACIÓN DE CLOUDFLARE WARP ---
if ! command -v warp-cli &> /dev/null; then
  echo "[INFO] Cloudflare WARP no está instalado. Instalando..."
  curl -fsSL https://pkg.cloudflareclient.com/pubkey.gpg | gpg --yes --dearmor --output /usr/share/keyrings/cloudflare-warp-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg] https://pkg.cloudflareclient.com/ $OS_CODENAME main" | tee /etc/apt/sources.list.d/cloudflare-client.list
  apt-get update -y
  apt-get install -y cloudflare-warp
  echo "[OK] Cloudflare WARP instalado correctamente."
else
  echo "[OK] Cloudflare WARP ya está instalado."
fi

# --- INSTALACIÓN DE TAILSCALE ---
if ! command -v tailscale &> /dev/null; then
  echo "[INFO] Tailscale no está instalado. Instalando..."
  curl -fsSL https://tailscale.com/install.sh | sh
  echo "[OK] Tailscale instalado correctamente."
else
  echo "[OK] Tailscale ya está instalado."
fi


echo "=== 2. DIAGNÓSTICO Y SANEAMIENTO DE DNS ==="
# Desbloquear resolv.conf de cualquier atributo inmutable
if lsattr /etc/resolv.conf 2>/dev/null | grep -q 'i'; then
  chattr -i /etc/resolv.conf
fi

# Crear backup de resolv.conf si es archivo físico
if [ -f /etc/resolv.conf ] && [ ! -L /etc/resolv.conf ]; then
  mv /etc/resolv.conf /etc/resolv.conf.backup.$(date +%F_%H-%M-%S)
fi

# Eliminar cabeceras o colas de resolución DNS estáticas
rm -f /etc/resolv.conf.head /etc/resolv.conf.tail

# Asegurar systemd-resolved
systemctl enable --now systemd-resolved
ln -sf /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
echo "[OK] DNS redirigido a systemd-resolved."


echo "=== 3. CONFIGURACIÓN E IDENTIDAD DE CLOUDFLARE WARP ==="
# Verificar si el cliente tiene un registro activo
if ! warp-cli registration show &> /dev/null; then
  echo "[INFO] No se detectó registro previo de WARP. Creando nueva identidad única..."
  warp-cli registration new
  echo "[OK] Nueva identidad de WARP registrada para esta máquina."
else
  echo "[OK] WARP ya tiene un registro de identidad en esta máquina. No se sobrescribirá."
fi

# Aplicar configuraciones de enrutamiento y exclusión (M73)
warp-cli mode warp
warp-cli tunnel ip reset || true
warp-cli tunnel host reset || true

echo "[INFO] Aplicando exclusiones (Split Tunneling)..."
warp-cli tunnel ip add-range 100.64.0.0/10       # Rango de Tailscale
warp-cli tunnel ip add-range 192.168.0.0/16     # Red Local LAN (ej. 192.168.1.X)
warp-cli tunnel ip add-range 10.0.0.0/8          # Red Local A
warp-cli tunnel ip add-range 172.16.0.0/12       # Red Local B
warp-cli tunnel ip add-range 198.41.192.0/24     # Rango M73 Excluido
warp-cli tunnel ip add-range 198.41.200.0/24     # Rango M73 Excluido
warp-cli tunnel host add ytb.lobosolitario.tk    # Host Excluido


echo "=== 4. CONFIGURACIÓN E INICIO DE SESIÓN DE TAILSCALE ==="
# Iniciar el servicio
systemctl enable --now tailscaled

# Ejecutar tailscale up. Si no está enlazado, mostrará el enlace de inicio de sesión en consola
echo "[INFO] Levantando Tailscale..."
echo "[ATENCIÓN] Si esta máquina no está enlazada, copia y abre la URL que aparecerá abajo:"
tailscale up --advertise-exit-node --accept-dns=true


echo "=== 5. REINICIO DE SERVICIOS Y CONEXIÓN FINAL ==="
systemctl restart NetworkManager
systemctl restart warp-svc
systemctl restart tailscaled

# Activar la conexión de WARP
warp-cli connect

echo -e "\n=== CONFIGURACIÓN DE RED APLICADA CON ÉXITO ==="
echo "La máquina posee ahora sus propias claves/identidades únicas y las políticas de enrutamiento armonizadas de M73."
