# 🛡️ Tailscale & Network Harmony (tails_conf)

Repositorio de scripts de aprovisionamiento, optimización de red y configuración de DNS para Linux (especialmente optimizado para Zorin OS, Ubuntu y Debian). 

Este repositorio contiene herramientas automatizadas para resolver conflictos de enrutamiento y aprovisionar identidades independientes para **Tailscale** y **Cloudflare WARP** sin colisiones ni cortes de internet.

---

## 🛠️ Herramientas Disponibles

| Script | Descripción | Casos de Uso |
| :--- | :--- | :--- |
| [`setup_network_harmony.sh`](./setup_network_harmony.sh) | **Coexistencia y DNS Armonizado:** Instala y configura Tailscale + WARP en el mismo sistema, resolviendo la guerra de rutas y saneando DNS vía `systemd-resolved`. | Servidores o PCs que requieran túneles concurrentes sin caídas de conexión. |
| [`tailscale_conf.sh`](./tailscale_conf.sh) | **Aprovisionamiento Automático:** Instala y autentica Tailscale de forma silenciosa usando una clave preconfigurada reutilizable. | Despliegue rápido de nodos cliente en tu tailnet. |

---

## 🚀 Métodos de Instalación y Ejecución Rápida (One-Liners)

Al tratarse de un repositorio **privado**, debes autenticar las solicitudes `curl` o `wget` usando un **Personal Access Token (PAT)** de GitHub. Reemplaza `TU_GITHUB_PAT` por tu token real.

### Opción A: A través de `curl` (Recomendado)

#### 1. Configurar Compatibilidad de Red (WARP + Tailscale + DNS)
```bash
curl -fsSL -H "Authorization: token TU_GITHUB_PAT" https://raw.githubusercontent.com/bywarmx/tails_conf/main/setup_network_harmony.sh | sudo bash
```

#### 2. Instalar y Aprovisionar únicamente Tailscale (Auth Key)
```bash
curl -fsSL -H "Authorization: token TU_GITHUB_PAT" https://raw.githubusercontent.com/bywarmx/tails_conf/main/tailscale_conf.sh | sudo bash
```

---

### Opción B: A través de `wget`

#### 1. Configurar Compatibilidad de Red (WARP + Tailscale + DNS)
```bash
wget --header="Authorization: token TU_GITHUB_PAT" -qO- https://raw.githubusercontent.com/bywarmx/tails_conf/main/setup_network_harmony.sh | sudo bash
```

#### 2. Instalar y Aprovisionar únicamente Tailscale (Auth Key)
```bash
wget --header="Authorization: token TU_GITHUB_PAT" -qO- https://raw.githubusercontent.com/bywarmx/tails_conf/main/tailscale_conf.sh | sudo bash
```

---

### Opción C: Método Tradicional (`git clone`)

Si prefieres descargar el repositorio localmente, inspeccionar el código y ejecutar de forma manual:

1. **Clona el repositorio** (autenticándote con tu PAT):
   ```bash
   git clone https://github.com/bywarmx/tails_conf.git
   cd tails_conf
   ```

2. **Otorga permisos de ejecución a los scripts**:
   ```bash
   chmod +x setup_network_harmony.sh tailscale_conf.sh
   ```

3. **Ejecuta el script deseado**:
   * Para red armonizada (WARP + Tailscale):
     ```bash
     sudo ./setup_network_harmony.sh
     ```
   * Para aprovisionar solo Tailscale:
     ```bash
     sudo ./tailscale_conf.sh
     ```

---

## 🔍 ¿Cómo funciona `setup_network_harmony.sh`?

Este configurador avanzado realiza las siguientes acciones en orden secuencial para garantizar la estabilidad de tu conexión a internet:

1. **Detección y Saneamiento de Secuestro DNS:** 
   * Comprueba si `/etc/resolv.conf` posee atributos de inmutabilidad (`+i`) creados por malware, bloqueadores o VPNs mal configuradas, y los elimina.
   * Respalda cualquier configuración física previa en `/etc/resolv.conf.backup.*`.
   * Desactiva inyecciones estáticas heredadas (`/etc/resolv.conf.head` y `.tail`).
   * Configura de forma transparente el servicio nativo **`systemd-resolved`** como el único gestor de DNS enlazando `/run/systemd/resolve/stub-resolv.conf` a `/etc/resolv.conf`.

2. **Instalación Inteligente:** 
   * Detecta si WARP o Tailscale no están instalados. De faltar alguno, añade las firmas de seguridad oficiales GPG y sus repositorios basados en tu versión del sistema operativo (por ejemplo, Ubuntu `noble` para Zorin OS 18), instalándolos sin intervención.

3. **Prevención de Conflictos de Identidad:**
   * Registra una **nueva y única identidad de WARP** para cada equipo mediante `warp-cli registration new` (si no existe una previa), asegurando que cada PC tenga su propia clave de cifrado y licencia.
   * Permite que Tailscale inicialice su base de datos local de forma independiente.

4. **Políticas de Split Tunneling (Coexistencia de Red):**
   * Configura las exclusiones en la tabla de rutas de WARP para impedir que capture el tráfico destinado a Tailscale (`100.64.0.0/10`) o a tu red LAN física (`192.168.0.0/16`, `10.0.0.0/8`, `172.16.0.0/12`), garantizando que ambos túneles operen en paralelo sin colisionar.

5. **Vinculación Interactiva:** 
   * Si Tailscale no ha iniciado sesión, el script detectará esto e imprimirá en la consola el enlace oficial de vinculación interactiva para que asocies la PC a tu Tailnet con un solo clic.

---

## ⚙️ Mantenimiento de `tailscale_conf.sh`

* La clave utilizada se encuentra configurada en la variable `AUTH_KEY`. Al ser de tipo **Reutilizable**, puedes aprovisionar tantos dispositivos simultáneos como requieras.
* **Expiración de Claves:** Por defecto, los dispositivos añadidos de forma estática expiran en 180 días. Puedes desactivar la expiración manualmente desde la consola web de Tailscale haciendo clic en los tres puntos (`...`) del dispositivo y seleccionando *Disable Key Expiry*, o asociando una **Etiqueta (Tag)** a la Auth Key generada.
