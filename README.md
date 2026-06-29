# 🛡️ Tailscale Automated Provisioning (tails_conf)

Un script en Bash profesional y auto-contenido diseñado para automatizar por completo la instalación, configuración e inicio de **Tailscale** en sistemas Linux. Cada nueva máquina se registra automáticamente bajo tu cuenta con una **identidad única**, evitando conflictos de enrutamiento y nombres duplicados.

---

## 🚀 Instalación Rápida (One-Liner)

Al tratarse de un repositorio **privado**, para ejecutar el instalador directamente en memoria mediante `curl` o `wget` debes autorizar la solicitud utilizando un **Personal Access Token (PAT)** de GitHub.

### Método 1: Ejecución directa con `curl` (Recomendado)
Reemplaza `TU_GITHUB_PAT` por tu token de acceso de GitHub:
```bash
curl -fsSL -H "Authorization: token TU_GITHUB_PAT" https://raw.githubusercontent.com/bywarmx/tails_conf/main/tailscale_conf.sh | sudo bash
```

### Método 2: Descarga con `wget` y ejecución
```bash
wget --header="Authorization: token TU_GITHUB_PAT" -qO- https://raw.githubusercontent.com/bywarmx/tails_conf/main/tailscale_conf.sh | sudo bash
```

---

## 🛠️ Método Tradicional (Git Clone)

Si prefieres tener el repositorio de forma local:

1. **Clona el repositorio** (necesitarás estar autenticado en Git o proveer tu PAT):
   ```bash
   git clone https://github.com/bywarmx/tails_conf.git
   cd tails_conf
   ```

2. **Ejecuta el configurador**:
   ```bash
   sudo ./tailscale_conf.sh
   ```

---

## 📋 ¿Qué hace el script bajo el capó?

1. **Chequeo e Instalación de Dependencias:** Revisa que `curl` y `systemctl` estén presentes; si no, los instala usando el gestor nativo (`apt`, `dnf`, `pacman`).
2. **Instalación de Tailscale:** Descarga y ejecuta de forma segura el instalador oficial de Tailscale.
3. **Persistencia de Servicio (Systemd):** Configura `tailscaled` para arrancar inmediatamente y asegura su inicio en cada reinicio del sistema.
4. **Registro Silencioso:** Autentica la máquina contra tu Tailnet utilizando la **Auth Key reutilizable** preconfigurada.
5. **Diagnóstico Completo:** Al terminar, imprime un panel a color con el nombre del host y las direcciones IP asignadas.

---

## ⚙️ Configuración y Mantenimiento

* La clave utilizada se encuentra definida de forma estática dentro del script (`AUTH_KEY`). Al ser de tipo **Reutilizable**, puedes aprovisionar tantas máquinas como desees simultáneamente.
* **Nota sobre Key Expiry:** Por defecto, los nuevos dispositivos tendrán la expiración de clave activada. Puedes desactivarla manualmente desde la consola web de Tailscale haciendo clic en los tres puntos (...) del dispositivo y seleccionando *Disable Key Expiry*, o asociando una **Etiqueta (Tag)** a la Auth Key en tu panel de administración.
