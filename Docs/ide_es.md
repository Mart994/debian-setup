---
sidebar_position: 5
---

# Entornos de Desarrollo (IDEs) y Herramientas de IA en Golden Dog Linux (Debian 13)

Esta guía explica de forma sencilla qué instala y cómo se usa cada script de la carpeta `IDE/` para programar con editores modernos y asistentes de Inteligencia Artificial.

> [!NOTE]
> **¿Qué es un IDE y qué hace esta carpeta? (Para principiantes)**
> - Un **IDE** (*Entorno de Desarrollo Integrado*) es el programa donde escribes y pruebas código (como un procesador de textos avanzado para programar).
> - Una herramienta **CLI** (*Command Line Interface*) es un programa que se usa directamente desde la terminal.
> - Todos los instaladores están optimizados para **Golden Dog Linux (Debian 13 Trixie)** con **KDE Plasma 6 (Wayland)**, activando gráficos nítidos en Wayland y menús contextuales en el gestor de archivos **Dolphin** (clic derecho -> *Abrir con...*).

---

## 1. Visual Studio Code (`IDE/vscode.sh`)

Instala **Visual Studio Code** desde el repositorio APT oficial de Microsoft, así se actualiza junto con el resto del sistema (`sudo apt upgrade`):

* **Qué hace por debajo**:
  - Descarga la clave de Microsoft a `/usr/share/keyrings/microsoft.gpg` y crea el repositorio en formato deb822 en `/etc/apt/sources.list.d/vscode.sources` (las mismas rutas que la documentación oficial, para que el paquete no duplique el repositorio).
  - Instala el paquete `code`.
  - Con `just kde-setup` se añade el menú contextual de Dolphin *"Abrir con VS Code"*.

* **Comandos disponibles**:
  ```bash
  just vscode                   # Instala VS Code (idempotente)
  ./IDE/vscode.sh --status      # Versión instalada y estado del repositorio (-s)
  ./IDE/vscode.sh --update      # Actualiza a la última versión (-u)
  ./IDE/vscode.sh --uninstall   # Desinstala VS Code y su repositorio, conserva ~/.config/Code (-r)
  ./IDE/vscode.sh --help        # Muestra la ayuda (-h)
  ```

---

## 2. Zed (`IDE/zed.sh`)

Instala el editor **Zed** con el instalador oficial (`curl -f https://zed.dev/install.sh | sh`), sin permisos de administrador, en `~/.local/zed.app` con el comando `~/.local/bin/zed`:

* **Qué hace por debajo**:
  - Ejecuta los comandos tal cual los publica la [documentación oficial](https://zed.dev/docs/linux); el propio instalador crea el acceso directo en el menú de aplicaciones.
  - Zed se actualiza solo desde la aplicación.
  - La desinstalación usa `zed --uninstall`, que pregunta si conservar tus preferencias.
  - Con `just kde-setup` se añade el menú contextual de Dolphin *"Abrir con Zed"*.
  - Requiere una GPU con soporte Vulkan (comprobable con `vkcube` del paquete `vulkan-tools`).

* **Comandos disponibles**:
  ```bash
  just zed                    # Instala Zed estable (idempotente)
  ./IDE/zed.sh --preview      # Instala el canal Preview (-p)
  ./IDE/zed.sh --force        # Reinstala Zed estable (-f)
  ./IDE/zed.sh --status       # Versión, rutas e integración con el escritorio (-s)
  ./IDE/zed.sh --uninstall    # Desinstala con 'zed --uninstall' (-r)
  ./IDE/zed.sh --help         # Muestra la ayuda (-h)
  ```

---

## 3. Claude Code (`IDE/claude.sh`)

Instala el asistente de programación en terminal **Claude Code** con el instalador nativo oficial, sin permisos de administrador, en `~/.local/bin/claude`:

* **Qué hace por debajo**:
  - Descarga `https://claude.ai/install.sh` a un archivo temporal y lo ejecuta como tu usuario (nunca como root, aunque lances el script con `sudo`).
  - Claude Code se actualiza solo en segundo plano; `--update` fuerza la actualización con `claude update`.
  - Avisa si hay otra instalación en el `PATH` (por ejemplo, una antigua de npm).

* **Comandos disponibles**:
  ```bash
  just claude                   # Instala Claude Code (idempotente)
  ./IDE/claude.sh --force latest  # Reinstala desde un canal (stable, latest) o versión concreta (-f)
  ./IDE/claude.sh --status      # Versión, binario y estado del PATH (-s)
  ./IDE/claude.sh --update      # Actualiza a la última versión (-u)
  ./IDE/claude.sh --uninstall   # Elimina el binario, conserva ~/.claude (-r)
  ./IDE/claude.sh --help        # Muestra la ayuda (-h)
  ```

---

## 4. OpenCode AI CLI (`IDE/opencode.sh`)

Instala y gestiona el asistente de programación en terminal **OpenCode AI** dentro de tu usuario usando **Mise** (un gestor moderno de herramientas):

* **Qué hace por debajo**:
  - Si `mise` no está instalado todavía, ejecuta automáticamente `../ProgrammingLanguages/mise.sh` para instalarlo.
  - Instala `opencode@latest` (o la versión que elijas) de forma global en Mise (`mise use --global`).
  - Limpia binarios antiguos (`~/.opencode/bin/opencode`, `~/.local/bin/opencode`, `~/.bashrc.d/opencode.sh`, `~/.zshrc.d/opencode.zsh`) para evitar conflictos de `PATH`.
  - Propaga el `PATH` de Mise a KDE Plasma 6 mediante `~/.config/environment.d/10-opencode.conf`, `systemctl --user` y `dbus`.

* **Comandos disponibles**:
  ```bash
  just opencode                         # Instala OpenCode vía Mise (-i / --install)
  ./IDE/opencode.sh --version 1.18.13   # Instala una versión concreta (-v o pasando la versión directa)
  ./IDE/opencode.sh --update            # Actualiza OpenCode a la última versión (-u)
  ./IDE/opencode.sh --force             # Fuerza la reinstalación (-f)
  ./IDE/opencode.sh --status            # Diagnóstico de Mise y OpenCode (-s)
  ./IDE/opencode.sh --uninstall         # Desinstala OpenCode conservando tu configuración (-r)
  ./IDE/opencode.sh --help              # Muestra la ayuda (-h)
  ```

---

## 5. Instalación Conjunta y Diagnóstico

```bash
just ides         # Instala VS Code, Zed, Claude Code y OpenCode de una vez
just ides-status  # Comprueba el estado de las 4 herramientas
```
