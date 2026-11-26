---
sidebar_position: 3
---

# Configuración de Terminal (Bash y Zsh) en Debian 13

Esta guía explica de forma sencilla qué hace cada archivo de la carpeta `Bash.Setup/` para hacer tu terminal más cómoda, segura y rápida, tanto en **Bash** como en **Zsh**.

> [!NOTE]
> **¿Cómo funciona esto? (Para principiantes)**
> Un **alias** es un atajo corto para no tener que escribir comandos largos (por ejemplo, escribir `ll` en vez de `eza -l --icons ...`).
> Todos los scripts de `Bash.Setup/` se enlazan automáticamente en `~/.bashrc.d/` (y en `~/.zshrc.d/` si usas Zsh) al ejecutar `just shell` (`./Setup/shell.sh`) o `just zsh` (`./Setup/zsh-setup.sh`), manteniendo tu `~/.bashrc` limpio.

---

## 1. Instalación y Carga Modular

La forma recomendada de activarlo todo es ejecutar:
```bash
just shell   # Instala herramientas modernas (eza, bat, fzf, zoxide...) y enlaza Bash.Setup
```
Si prefieres hacerlo manualmente, el bloque en `~/.bashrc` carga cada archivo `*.sh` legible de `~/.bashrc.d/` (y `Setup/shell.sh` / `Setup/zsh-setup.sh` añaden también la inicialización de `fzf` y `zoxide`).

---

## 2. Variables de Entorno (`environment.sh`)

Configura el entorno base para la terminal y las aplicaciones gráficas en KDE Plasma 6 Wayland:
- **Editor y paginador**: `EDITOR` y `VISUAL` usan `nvim` (o `nano` si Neovim no está instalado); `PAGER="less"` con colores para leer manuales (`man`).
- **Wayland / KDE / Electron**: `GDK_BACKEND="wayland,x11,*"`, `QT_QPA_PLATFORM="wayland;xcb"`, `QT_QPA_PLATFORMTHEME="kde"`, `QT_AUTO_SCREEN_SCALE_FACTOR=1`, `MOZ_ENABLE_WAYLAND=1`, `ELECTRON_OZONE_PLATFORM_HINT="auto"`.
- **Rutas (`PATH`)**: Añade automáticamente (si existen) `~/bin`, `~/.local/bin`, `~/.cargo/bin`, y `~/go/bin`.
- **Herramientas y servicios**:
  - Carga `nvm` (Node.js) desde `~/.nvm` si está instalado y tu `~/.bashrc`/`~/.zshrc` no lo cargó ya.
  - `DOCKER_HOST` apuntando al socket rootless de Podman si está activo (salvo que Docker Engine esté instalado).
  - `LIBVIRT_DEFAULT_URI="qemu:///system"` para máquinas virtuales KVM.
  - `GPG_TTY`, `UV_LINK_MODE="copy"` (para Python `uv`).

---

## 3. Comportamiento e Historial (`options.sh` e `history.sh`)

### Comportamiento Inteligente (`options.sh`)
- **Bash**: Activa `autocd` (entrar en carpetas escribiendo solo su nombre), `cdspell` / `dirspell` (corrige pequeños errores al escribir rutas), `globstar` (`**/*.ext`) y `checkwinsize`. Configura Readline para autocompletado sin distinguir mayúsculas y con colores.
- **Zsh**: Activa `AUTO_CD`, `CORRECT`, `AUTO_PUSHD`, `PUSHD_IGNORE_DUPS`, `NO_CASE_GLOB`, `EXTENDED_GLOB`, `INTERACTIVE_COMMENTS` y menú visual de autocompletado (`zstyle`).

### Historial de Comandos (`history.sh`)
- **Bash**: Guarda hasta **10.000** comandos en memoria y **20.000** en `~/.bash_history`, añade fecha y hora (`HISTTIMEFORMAT="%F %T "`), usa `histappend` y `cmdhist`, e ignora duplicados y comandos triviales (`HISTCONTROL=ignoreboth:erasedups`, `HISTIGNORE`).
- **Zsh**: Guarda **20.000** comandos en `~/.zsh_history` con compartición inmediata entre pestañas (`SHARE_HISTORY`), deduplicación automática (`HIST_IGNORE_ALL_DUPS`, `HIST_SAVE_NO_DUPS`) y `HISTORY_IGNORE`.

---

## 4. Aliases (`aliases.sh`)

Solo se incluyen los atajos de listado y `ff`; añade aquí los tuyos:
- **Listado moderno**: Usa `eza` (o `lsd` / `ls`) para `ls`, `ll`, `la`, `lt` (por fecha) y `tree`.
- **Fastfetch**: `ff` muestra el resumen del sistema.

---

## 5. Funciones Útiles (`functions.sh`)

- **Carpetas y búsqueda**: `mkcd <dir>` (crea y entra), `up <N>` (sube N niveles), `duh` (tamaño de carpetas ordenado), `psgrep <nombre>`, `hg <texto>` (busca en el historial).
- **Copias y compresión**: `backup <archivo>` (alias `backup_file`, crea copia con fecha/hora), `extract <archivo>` (descomprime `.zip`, `.tar.gz`, `.tar.xz`, `.tar.zst`, `.7z`, `.rar`, `.bz2`, etc.) y `compress <formato> <origen>` (`tar.gz`, `tar.bz2`, `tar.xz`, `zip`, `7z`).
- **Multimedia**: `webm2mp4`, `transcode-video-1080p`, `img2jpg`, `img2png`.

---

## 6. Podman (`podman-functions.sh`)

- Funciones: `pexec` (alias `psh`), `plogs`, `pinfo`, `pcp`, `pclean-all`, `prm-stopped`, `prmi-dangling`, `pstop-all`, `prm-all`, `prmi-all`, `quadlet-status`, `quadlet-logs`.
- Aliases: `p` (`podman`), `pps`, `psa`, `pi`, `pv`, `quadlet-reload`.
