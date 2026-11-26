---
sidebar_position: 6
---

# Gestión de Lenguajes de Programación en Debian 13

Esta guía explica de forma sencilla cómo instalar, actualizar y mantener los lenguajes de programación incluidos en la carpeta `ProgrammingLanguages/`.

> [!NOTE]
> **¿Cómo se organizan los lenguajes aquí? (Para principiantes)**
> En lugar de mezclar versiones globales en todo el sistema, usamos herramientas modernas que mantienen todo ordenado y limpio:
> - **nvm**: El gestor de versiones de Node.js, instalado en tu usuario (`~/.nvm`).
> - **uv**: Gestor de proyectos y versiones de Python, instalado en `~/.local/bin` con su instalador oficial.
> - **Rustup**: El instalador oficial de Rust.
> - **APT (Debian nativo)**: Para Python del sistema y OpenJDK 21 (Java), garantizando máxima estabilidad.

---

## 1. Runtimes de Lenguajes y SDKs

### Node.js LTS vía nvm (`nodejs.sh`)
* **nvm**: Instala la última versión publicada de **nvm** en `~/.nvm` sin tocar `~/.bashrc` ni `~/.zshrc` (se carga desde `Bash.Setup/environment.sh`). Si ya usas nvm, lo detecta y no lo reinstala.
* **Node.js y Corepack**: Instala la última **LTS**, la fija como versión por defecto (`nvm alias default lts/*`) y activa **Corepack** para usar `pnpm` y `yarn`. Comprueba `build-essential`, `curl` y `python3` para compilar módulos nativos (`node-gyp`).
* **Por proyecto**: Usa un archivo `.nvmrc` y `nvm use`.
* **Comandos**: `just node`, `just node --status` (`-s`), `just node --update` (`-u`, instala la nueva LTS y migra los paquetes globales), `just node --help` (`-h`).

### Python Nativo + Gestor `uv` (`python.sh` y `python-uv-init.sh`)
* **Protección del sistema (PEP 668)**: Debian 13 usa `/usr/bin/python3` para herramientas críticas del sistema (APT, UFW, KDE). Por eso `python.sh` **no instala ningún Python global** y solo verifica los paquetes nativos (`python3`, `python3-venv`, `python3-pip`, `git`, `curl`, `build-essential`, `libssl-dev`).
* **Entornos aislados con `uv`**: Instala `uv` (y `uvx`) en `~/.local/bin` con el instalador oficial de Astral (`uv self update` para actualizar), activa `UV_LINK_MODE=copy` y `PYTHONUNBUFFERED=1` en `10-python.conf`, shells y autocompletado, y enlaza el asistente [`python-uv-init.sh`](../ProgrammingLanguages/python-uv-init.sh) en `~/.local/bin/py-project`.
* **Comandos**: `just python`, `just python --status` (`-s`), `just python --update` (`-u`), `just python-uv` (asistente de proyectos; consulta la [Guía práctica de Python con `uv`](./python_uv_es.md)).

---

## 2. Entorno de Rust (`rust.sh`)

Configura **Rustup**, **Cargo** y herramientas de compilación ultrarrápida:

1. **Dependencias del sistema**: Instala vía APT solo lo que falte de `build-essential`, `cmake`, `libssl-dev`, `pkg-config`, `clang`, `libclang-dev`, `curl`, `mold` y `sccache`.
2. **Rustup y componentes**: Instala el toolchain `stable` (`--profile default --no-modify-path`) junto con `rust-analyzer`, `clippy`, `rustfmt` y `rust-src`, además de `cargo-binstall`, `cargo-update` y `cargo-watch`.
3. **Configuración de Cargo (`~/.cargo/config.toml`)**: Activa compilación multinúcleo (`jobs = NPROC`), caché de compilación `sccache` y el enlazador `clang` + `mold` (`-C link-arg=-fuse-ld=mold`).
4. **Integración y comandos**: Configura `10-rust.conf`, `~/.bashrc.d/rust.sh`, `~/.zshrc.d/rust.zsh` y autocompletado de `rustup` y `cargo`.
   ```bash
   just rust           # Instala y optimiza Rust
   just rust --status  # Diagnóstico completo (-s)
   just rust --update  # Actualiza rustup, toolchains y paquetes de cargo (-u)
   ```

---

## 3. OpenJDK 21 LTS (`java.sh`)

Instala **Java 21** y herramientas de construcción:

* **Paquetes APT**: `openjdk-21-jdk`, `openjdk-21-jre`, `ca-certificates`, `ca-certificates-java`, `maven`, `curl`, `pcscd` y `libnss3-tools` (soporte para tarjetas inteligentes, DNIe y AutoFirma).
* **Optimización automática según tu RAM**: Configura `JAVA_HOME`, `_JAVA_AWT_WM_NONREPARENTING=1` y suavizado de fuentes (`JAVA_TOOL_OPTIONS`) para Wayland, `MAVEN_ARGS="-T 1C"`, y asigna memoria dinámica (`4096m`/`4g` si tienes >= 15 GB de RAM, o `2048m`/`2g` en equipos con menos RAM).
* **Propiedades de Gradle**: Genera `~/.gradle/gradle.properties` optimizado (daemon, paralelo, `workers.max`, caché y `vfs.watch`). *(Nota: configura las propiedades de rendimiento de Gradle, pero no instala el binario global de Gradle porque los proyectos modernos usan `./gradlew`).*
* **Comandos**:
  ```bash
  just java                 # Instala y optimiza OpenJDK 21 y Maven
  just java --status        # Diagnóstico de Java, JAVA_HOME, Maven y Gradle (-s)
  just java --alternatives  # Muestra versiones de Java instaladas (-a)
  just java --update        # Actualiza OpenJDK y Maven vía APT (-u)
  ```

---

## 4. Resumen de Comandos con `just`

Tanto desde la raíz del repositorio como dentro de `ProgrammingLanguages/`, puedes usar:

```bash
just languages          # Instala Node.js LTS (nvm), Python/uv, Rust y OpenJDK 21
just languages-status   # Diagnóstico completo de todos los lenguajes
just node [opciones]    # Gestiona Node.js LTS vía nvm + Corepack (--status, --update)
just python [opciones]  # Verifica Python nativo + gestiona uv (--status, --update)
just python-uv          # Crea un nuevo proyecto Python aislado con uv
just rust [opciones]    # Gestiona Rust + Mold + sccache (--status, --update)
just java [opciones]    # Gestiona OpenJDK 21 + Maven (--status, --alternatives, --update)
```
