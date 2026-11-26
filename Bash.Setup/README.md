# 🚀 Bash.Setup - Golden Dog Linux (Debian 13 KDE Plasma)

Colección de scripts de configuración modular y funciones avanzadas para potenciar la terminal Bash y Zsh en **Golden Dog Linux** (basado en **Debian 13 Trixie** con **KDE Plasma** sobre **Wayland**).

Este directorio organiza de forma modular los alias, variables de entorno, utilidades multimedia, gestores de contenedores (Podman) y atajos de escritorio sin dependencias de entornos heredados.

---

## 📁 Estructura del Módulo

| Archivo | Descripción |
| :--- | :--- |
| `aliases.sh` | Atajos de listado (`ls`, `ll`, `la`, `lt`, `tree` con `eza`) y `ff` (fastfetch). Añade aquí tus propios aliases. |
| `environment.sh` | Variables globales (`EDITOR`, `PATH`, Wayland, integración Qt/KDE, `DOCKER_HOST`, `LIBVIRT_DEFAULT_URI`) y carga de `nvm`. |
| `functions.sh` | Navegación (`mkcd`, `up`), búsqueda (`psgrep`, `duh`, `hg`), copias y compresión (`backup`, `extract`, `compress`) y multimedia (FFmpeg / ImageMagick). |
| `history.sh` | Configuración optimizada del historial (10k/20k comandos en Bash con marcas de tiempo, compartición y deduplicación inmediata en Zsh). |
| `options.sh` | Comportamiento avanzado de shell (`autocd`, corrección de typos con `cdspell`, globbing extendido y completado insensible a mayúsculas). |
| `podman-functions.sh` | Funciones y atajos para contenedores Podman y unidades Quadlets rootless de systemd. |

---

## 🛠️ Instalación e Integración

Para activar todas estas funcionalidades de forma modular, ejecuta `./Setup/shell.sh`, el cual enlazará automáticamente estos scripts en `~/.bashrc.d/` (y en `~/.zshrc.d/` si existe Zsh):

```bash
mkdir -p ~/.bashrc.d
ln -sf ~/Workspace/Repositorios/GoldenDogLinux/Bash.Setup/*.sh ~/.bashrc.d/
```

Y añade el cargador modular a tu `~/.bashrc`:

```bash
if [ -d "$HOME/.bashrc.d" ]; then
    for script in "$HOME/.bashrc.d"/*.sh; do
        [ -r "$script" ] && source "$script"
    done
    unset script
fi
```

---

## 🛡️ Seguridad y Cortafuegos
- **UFW Nativo:** Todos los atajos de firewall (`fw`, `fw-status`, `fw-numbered`, `fw-reload`, `fw-allow`, `fw-deny`) operan con `ufw`, preinstalado y configurado en Golden Dog Linux.
- **Protección de Archivos:** Operaciones interactivas por defecto (`rm -i`, `cp -i`, `mv -i`, `ln -i`, `chown/chmod/chgrp --preserve-root`).
