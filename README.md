# 🐕 Golden Dog Linux — Asistente de Configuración (Debian 13 KDE Plasma)

Este repositorio contiene una colección organizada, modular y automatizada de scripts para dejar a punto **Golden Dog Linux** (<https://goldendoglinux.org/>), una distribución minimalista basada en **Debian GNU/Linux 13 (Trixie)** con **KDE Plasma (Wayland)**, que incluye **Cockpit** y **UFW** preinstalados y configurados.

> [!TIP]
> **¿Eres nuevo/a en Linux o buscas una guía sencilla sin tecnicismos?**
> 👉 **[Lee aquí la Guía Fácil Paso a Paso (`Docs/guia_rapida_es.md`)](./Docs/guia_rapida_es.md)** con explicaciones claras para cualquier nivel.

> [!IMPORTANT]
> **Apariencia de KDE 100% intacta:** Golden Dog Linux trae una personalización visual propia muy cuidada. Ninguno de los scripts de este repositorio modifica temas globales, colores, iconos, cursores, paneles, fondos de pantalla ni decoraciones de ventana de KDE Plasma.

---

## 🚀 Inicio Rápido en 3 Pasos (Para Todos los Usuarios)

Si acabas de instalar **Golden Dog Linux** en cualquier PC o portátil con procesador **AMD** o **Intel** _(tarjetas gráficas Nvidia excluidas)_:

### 1. Abre la terminal e instala `git` y `just`

```bash
sudo apt update && sudo apt install -y git just
```

### 2. Descarga este proyecto

```bash
mkdir -p ~/Workspace/Repositorios
cd ~/Workspace/Repositorios
git clone https://github.com/GoldendogLinux/GoldenDogLinux.git
cd GoldenDogLinux
```

### 3. Ejecuta la configuración automática (o elige solo lo que necesites)

```bash
# Opción A: Configurar TODO automáticamente (detecta si tu equipo es AMD o Intel)
just setup-all

# Opción B: Configurar solo la base del sistema + multimedia + apps de escritorio (sin herramientas de programación)
just post-install multimedia flatpak chrome kde-setup tuning security
```

Cuando termine, **reinicia tu ordenador** y tendrás todos los drivers, códecs multimedia, tienda de aplicaciones y optimizaciones listas.

---

## 🎯 ¿Qué hace cada comando? (Tabla Rápida)

Puedes instalar todo de golpe con `just setup-all` o ejecutar **solo la pieza que quieras** en cualquier momento:

| Comando Fácil         | ¿Para qué sirve?                                                                                                                                                               | Comprobar su estado                     |
| :-------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :-------------------------------------- |
| `just post-install`   | Instala drivers **AMD** o **Intel**, microcódigo, audio **PipeWire**, **ZRAM** y soporte **Flatpak** en KDE Discover.                                                          | `just amd-status` / `just intel-status` |
| `just multimedia`     | Instala todos los códecs de vídeo/audio (**FFmpeg**, **GStreamer**), aceleración **VA-API** y miniaturas de vídeo en Dolphin.                                                  | `just multimedia-status`                |
| `just kde-setup`      | Mejora **Dolphin** (vista detallada y miniaturas), añade el atajo `Ctrl+Alt+T` y menús de clic derecho (**sin tocar tu tema visual**).                                         | `just kde-status`                       |
| `just flatpak`        | Configura el catálogo **Flathub** e instala utilidades base (**Flatseal**, **Warehouse**) para instalar apps como VLC, Spotify o LibreOffice.                                  | `just flatpak-status`                   |
| `just chrome`         | Instala el navegador **Google Chrome** oficial con aceleración de vídeo Wayland.                                                                                               | `just chrome-status`                    |
| `just firefox`        | Instala el navegador **Mozilla Firefox** oficial (`.deb` nativo en español).                                                                                                   | `just firefox-status`                   |
| `just tuning`         | Acelera el sistema: memoria **ZRAM** al 50%, red **TCP BBR**, apagado rápido y exclusiones de carpetas pesadas en **KDE Baloo**.                                               | `just tuning-status`                    |
| `just security`       | Configura el cortafuegos **UFW** nativo permitiendo **Cockpit** (`9090`), **KDE Connect**, contenedores **Podman** y máquinas virtuales **KVM**.                               | `just security-status`                  |
| `just cockpit`        | Optimiza el panel web preinstalado **Cockpit** (`https://localhost:9090`), añade módulos extra (`podman`, `files`, `sosreport`) y activa ahorro de batería (`IdleTimeout=15`). | `just cockpit-status`                   |
| `just shell`          | Instala herramientas modernas de terminal (`eza`, `bat`, `fzf`, `zoxide`, `btop`, `ripgrep`) y activa los atajos de `Bash.Setup`.                                              | `just shell-status`                     |
| `just zsh`            | _(Opcional)_ Configura **Zsh** modular (`~/.zshrc.d`) con Powerline, resaltado de sintaxis y autosugerencias (`just zsh-default` para fijarlo).                                | `just zsh-status`                       |
| `just kitty`          | Instala y configura la terminal **Kitty** acelerada por GPU con desenfoque Wayland y tema Catppuccin Mocha.                                                                    | `just kitty-status`                     |
| `just fonts`          | Instala las fuentes **Nerd Fonts** (`JetBrainsMono`, `FiraCode`, `CascadiaCode`, `Meslo`, `Hack`) para ver iconos en la terminal.                                              | `just fonts-status`                     |
| `just fastfetch`      | Configura el resumen visual del sistema (**Fastfetch** — escribe `ff` en la terminal para verlo).                                                                              | `just fastfetch-status`                 |
| `just languages`      | _(Para desarrolladores)_ Instala **Mise**, **Node.js LTS**, **Python + uv**, **Rust** y **OpenJDK 21**.                                                                        | `just languages-status`                 |
| `just git-setup`      | _(Para desarrolladores)_ Instala y configura **Git**, **Git-Delta**, **Lazygit** y **GitHub CLI (`gh`)**.                                                                      | `just git-status`                       |
| `just ides`           | _(Para desarrolladores)_ Instala **Visual Studio Code**, **Zed**, **Claude Code** y **OpenCode AI**.                                                                           | `just ides-status`                      |
| `just podman-setup`   | _(Para desarrolladores)_ Configura contenedores **Podman Rootless** y servicios **Quadlets** de systemd.                                                                       | `just podman-status`                    |
| `just virtualization` | _(Avanzado)_ Configura máquinas virtuales **KVM/QEMU** con **Virt-Manager** y **Cockpit Machines**.                                                                            | `just virtualization-status`            |

---

## 📚 Índice de Documentación (`Docs/`)

Toda la documentación está disponible en español e inglés dentro de la carpeta [`Docs/`](./Docs/):

1. 🌟 **[Guía Fácil Paso a Paso (Para Todos los Niveles)](./Docs/guia_rapida_es.md)**
2. ⚙️ **[Configuración del Sistema, KDE y Multimedia](./Docs/setup_es.md)**
3. 🛡️ **[Seguridad y Cortafuegos UFW](./Docs/seguridad_es.md)**
4. 📦 **[Aplicaciones de Escritorio (Flatpak / Flathub)](./Docs/apps_es.md)**
5. 🐚 **[Terminal, Atajos y Funciones (`Bash.Setup`)](./Docs/bash_es.md)**
6. 🐙 **[Control de Versiones (Git, Delta, Lazygit, GitHub CLI)](./Docs/git_es.md)**
7. 💻 **[Entornos de Desarrollo e IA (VS Code, Zed, Claude Code y OpenCode)](./Docs/ide_es.md)**
8. 🐍 **[Lenguajes de Programación (Mise, Node, Python, Rust, Java)](./Docs/languages_es.md)**
9. 🧪 **[Guía Práctica de Proyectos Python con `uv` (`py-project`)](./Docs/python_uv_es.md)**
10. 🐳 **[Contenedores Podman Rootless y Quadlets](./Docs/podman_es.md)**
11. 🖥️ **[Virtualización KVM/QEMU con Virt-Manager y Cockpit](./Docs/virtualizacion_es.md)**

---

## 📂 Organización Técnica del Repositorio

- **[`Setup/`](./Setup/)**: Scripts independientes de sistema, hardware (`amd-setup.sh`, `intel-setup.sh`), escritorio (`kde-settings.sh`, `kitty.sh`, `fastfetch.sh`, `fonts.sh`), shell (`shell.sh`, `zsh-setup.sh`, `starship.sh`), navegadores (`chrome.sh`, `firefox.sh`), multimedia (`multimedia.sh`, `flatpak.sh`, `yt-dlp-setup.sh`), rendimiento (`debian-tuning.sh`, `zram-setup.sh`) y seguridad/administración (`seguridad.sh`, `cockpit.sh`).
- **[`Bash.Setup/`](./Bash.Setup/)**: Configuración modular para **Bash** (`~/.bashrc.d`) y **Zsh** (`~/.zshrc.d`) con atajos útiles (`aliases.sh`, `functions.sh`, `kde_settings.sh`, `podman-functions.sh`, `rclone_aliases.sh`, `yt-dlp_aliases.sh`).
- **[`ProgrammingLanguages/`](./ProgrammingLanguages/)**: Gestión limpia de runtimes con `mise.sh`, proyectos Python aislados con `uv` (`python.sh`, `python-uv-init.sh`), `nodejs.sh`, `rust.sh` (con `mold` y `sccache`) y `java.sh` (OpenJDK 21 + Maven/Gradle).
- **[`IDE/`](./IDE/)**: Instaladores y actualizadores para `git.sh`, `vscode.sh`, `zed.sh`, `claude.sh` y `opencode.sh`.
- **[`Podman/`](./Podman/)**: Ecosistema de contenedores rootless con Quadlets de systemd, plantillas de proyectos y el asistente `podman-utils`.
- **[`Virtualizacion/`](./Virtualizacion/)**: Aprovisionamiento de KVM/QEMU, Libvirt, aceleración 3D VirGL, Polkit sin contraseña e integración con Cockpit y UFW.
