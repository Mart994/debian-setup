# Asistente de Configuración para Debian 13 KDE Plasma

## Créditos

Basado en [Golden Dog Linux — Asistente de Configuración (Debian 13 KDE Plasma)](https://github.com/scaballeroq/GoldenDogLinux)

Este repositorio contiene una colección organizada, modular y automatizada de scripts para dejar a punto **Debian GNU/Linux 13 (Trixie)** con **KDE Plasma (Wayland)**.

---

## Inicio Rápido

### 1. Abre la terminal e instala `git` y `just`

```bash
sudo apt update && sudo apt install -y git just
```

### 2. Descarga este proyecto

```bash
mkdir -p ~/git
cd ~/git
git clone https://github.com/Mart994/debian-setup
cd debian-setup
```

### 3. Abre el menú interactivo (recomendado)

```bash
just
```

Elige con números qué instalar: el setup completo o cada parte por separado (sistema, seguridad, terminal, IDEs, lenguajes, contenedores…). Al terminar cada opción, el menú te dice si salió bien y vuelve a mostrarse.

### 4. O ejecuta los comandos `just` directamente

```bash
# Opción A: Configurar TODO automáticamente (detecta si tu equipo es AMD o Intel)
just setup-all

# Opción B: Configurar solo la base del sistema + multimedia + apps de escritorio (sin herramientas de programación)
just post-install multimedia flatpak kde-setup tuning security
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
| `just remove-kdepim`  | _(Opcional)_ Desinstala **KMail**, **Akonadi** y las apps de **KDE PIM** sin tocar el escritorio (`just remove-kdepim-all` también borra sus datos y bloquea la reinstalación). | `just kdepim-status`                    |
| `just flatpak`        | Configura el catálogo **Flathub** e instala utilidades base (**Flatseal**, **Warehouse**) para instalar apps como VLC, Spotify o LibreOffice.                                  | `just flatpak-status`                   |
| `just firefox`        | Instala el navegador **Mozilla Firefox** oficial (`.deb` nativo en español).                                                                                                   | `just firefox-status`                   |
| `just tuning`         | Acelera el sistema: memoria **ZRAM** al 50%, red **TCP BBR**, apagado rápido e indexación ligera en **KDE Baloo**.                                               | `just tuning-status`                    |
| `just security`       | Configura el cortafuegos **UFW** nativo permitiendo **Cockpit** (`9090`), **KDE Connect**, contenedores **Podman** y máquinas virtuales **KVM**.                               | `just security-status`                  |
| `just cockpit`        | Optimiza el panel web preinstalado **Cockpit** (`https://localhost:9090`), añade módulos extra (`podman`, `files`, `sosreport`) y activa ahorro de batería (`IdleTimeout=15`). | `just cockpit-status`                   |
| `just shell`          | Instala herramientas modernas de terminal (`eza`, `bat`, `fzf`, `zoxide`, `btop`, `ripgrep`) y activa los atajos de `Bash.Setup`.                                              | `just shell-status`                     |
| `just zsh`            | _(Opcional)_ Instala **Oh My Zsh** y **Powerlevel10k** desde GitHub, despliega los dot files de `ZSH/` y configura `~/.zshrc.d` (`just zsh-default` para fijarlo).             | `just zsh-status`                       |
| `just kitty`          | Instala y configura la terminal **Kitty** acelerada por GPU con desenfoque Wayland y los archivos de `Kitty/` (tema Tomorrow Night Eighties).                                 | `just kitty-status`                     |
| `just fonts`          | Instala las fuentes **Nerd Fonts** (`JetBrainsMono`, `FiraCode`, `CascadiaCode`, `Meslo`, `Hack`) para ver iconos en la terminal.                                              | `just fonts-status`                     |
| `just fastfetch`      | Configura el resumen visual del sistema (**Fastfetch** — escribe `ff` en la terminal para verlo).                                                                              | `just fastfetch-status`                 |
| `just languages`      | _(Para desarrolladores)_ Instala **Node.js LTS** (nvm), **Python + uv**, **Rust** y **OpenJDK 21**.                                                                        | `just languages-status`                 |
| `just git-setup`      | _(Para desarrolladores)_ Instala y configura **Git**, **Git-Delta**, **Lazygit** y **GitHub CLI (`gh`)**.                                                                      | `just git-status`                       |
| `just ides`           | _(Para desarrolladores)_ Instala **Visual Studio Code**, **Zed**, **Claude Code** y **OpenCode AI**.                                                                           | `just ides-status`                      |
| `just podman-setup`   | _(Para desarrolladores)_ Configura contenedores **Podman Rootless** y servicios **Quadlets** de systemd.                                                                       | `just podman-status`                    |
| `just docker`         | _(Opcional)_ Instala **Docker Engine** oficial (compose y buildx) junto a Podman.                                                                                              | `just docker-status`                    |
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
8. 🐍 **[Lenguajes de Programación (Node, Python, Rust, Java)](./Docs/languages_es.md)**
9. 🧪 **[Guía Práctica de Proyectos Python con `uv` (`py-project`)](./Docs/python_uv_es.md)**
10. 🐳 **[Contenedores Podman Rootless y Quadlets](./Docs/podman_es.md)**
11. 🖥️ **[Virtualización KVM/QEMU con Virt-Manager y Cockpit](./Docs/virtualizacion_es.md)**

---

## 📂 Organización Técnica del Repositorio

- **[`Setup/`](./Setup/)**: Scripts independientes de sistema, hardware (`amd-setup.sh`, `intel-setup.sh`), escritorio (`kde-settings.sh`, `kitty.sh`, `fastfetch.sh`, `fonts.sh`), shell (`shell.sh`, `zsh-setup.sh`), navegador (`firefox.sh`), multimedia (`multimedia.sh`, `flatpak.sh`), rendimiento (`debian-tuning.sh`, `zram-setup.sh`) y seguridad/administración (`seguridad.sh`, `cockpit.sh`).
- **[`Bash.Setup/`](./Bash.Setup/)**: Configuración modular para **Bash** (`~/.bashrc.d`) y **Zsh** (`~/.zshrc.d`) con atajos útiles (`aliases.sh`, `functions.sh`, `podman-functions.sh`).
- **[`ZSH/`](./ZSH/)**: Dot files canónicos de Zsh (`.zshrc`, `.zsh_aliases`, `.p10k.zsh`) desplegados por `Setup/zsh-setup.sh`.
- **[`Kitty/`](./Kitty/)**: Configuración canónica de Kitty (`kitty.conf` y temas) desplegada por `Setup/kitty.sh`.
- **[`ProgrammingLanguages/`](./ProgrammingLanguages/)**: Node.js con nvm (`nodejs.sh`), proyectos Python aislados con `uv` (`python.sh`, `python-uv-init.sh`), `nodejs.sh`, `rust.sh` (con `mold` y `sccache`) y `java.sh` (OpenJDK 21 + Maven/Gradle).
- **[`IDE/`](./IDE/)**: Instaladores y actualizadores para `git.sh`, `vscode.sh`, `zed.sh`, `claude.sh` y `opencode.sh`.
- **[`Podman/`](./Podman/)**: Ecosistema de contenedores rootless con Quadlets de systemd, plantillas de proyectos y el asistente `podman-utils`.
- **[`Docker/`](./Docker/)**: Instalador opcional de **Docker Engine** (`docker.sh`) que convive con Podman.
- **[`Virtualizacion/`](./Virtualizacion/)**: Aprovisionamiento de KVM/QEMU, Libvirt, aceleración 3D VirGL, Polkit sin contraseña e integración con Cockpit y UFW.
