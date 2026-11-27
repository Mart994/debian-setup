#!/bin/bash
# ==============================================================================
# nodejs.sh - Instalación de Node.js (última LTS) vía nvm
# Debian 13 (Trixie) | KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Instala nvm (última versión publicada) en ~/.nvm, sin root.
# - El instalador de nvm se ejecuta con PROFILE=/dev/null: no toca ~/.bashrc ni
#   ~/.zshrc. La carga de nvm la hace Bash.Setup/environment.sh (bash y zsh).
# - Instala Node.js LTS, lo fija como versión por defecto y habilita Corepack
#   (pnpm / yarn).
# - Dependencias de compilación para módulos nativos (node-gyp).
# - Comandos CLI: --status / -s, --update / -u, --help / -h.
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 1. DETECCIÓN DE USUARIO Y PRIVILEGIOS
# ------------------------------------------------------------------------------
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    REAL_USER="$SUDO_USER"
    USER_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_USER="${USER:-$(id -un)}"
    USER_HOME="${HOME:-/home/$REAL_USER}"
fi

if [ "$EUID" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

NVM_DIR="$USER_HOME/.nvm"
NVM_FALLBACK_VERSION="v0.40.3"

run_as_user() {
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        sudo -u "$REAL_USER" env HOME="$USER_HOME" USER="$REAL_USER" NVM_DIR="$NVM_DIR" \
            COREPACK_ENABLE_DOWNLOAD_PROMPT=0 PATH="/usr/local/bin:/usr/bin:/bin" "$@"
    else
        env NVM_DIR="$NVM_DIR" COREPACK_ENABLE_DOWNLOAD_PROMPT=0 "$@"
    fi
}

# Ejecuta un comando con nvm cargado (nvm es una función de shell, no un binario)
with_nvm() {
    run_as_user bash -c '. "$NVM_DIR/nvm.sh" && '"$1"
}

has_nvm() {
    [ -s "$NVM_DIR/nvm.sh" ]
}

# ------------------------------------------------------------------------------
# 2. AYUDA Y ESTADO
# ------------------------------------------------------------------------------
show_help() {
    cat <<EOF
🟢 Instalador de Node.js (LTS) vía nvm

Uso:
  $0 [OPCIÓN]

Opciones:
  (sin argumentos)    Instala nvm y Node.js LTS (idempotente) y habilita Corepack.
  --update, -u        Instala la última LTS y migra los paquetes globales de la actual.
  --status, -s        Muestra versiones de nvm, Node.js, npm, pnpm y yarn.
  --help, -h          Muestra este mensaje de ayuda.

Notas:
  • nvm vive en $NVM_DIR y se carga desde Bash.Setup/environment.sh.
  • En cada proyecto puedes fijar versión con un archivo .nvmrc y 'nvm use'.
EOF
}

show_status() {
    echo "================================================================="
    echo "🔍 ESTADO DE NODE.JS (NVM)"
    echo "================================================================="
    if ! has_nvm; then
        echo "• nvm:        ❌ No instalado ($NVM_DIR)"
        echo "================================================================="
        return 0
    fi
    echo "• nvm:        ✅ $(with_nvm 'nvm --version' 2>/dev/null || echo 'instalado') ($NVM_DIR)"
    echo "• Default:    $(with_nvm 'nvm version default' 2>/dev/null || echo 'sin definir')"
    echo "• Node.js:    $(with_nvm 'nvm use --silent default >/dev/null && node --version' 2>/dev/null || echo 'No instalado')"
    echo "• npm:        $(with_nvm 'nvm use --silent default >/dev/null && npm --version' 2>/dev/null || echo 'No disponible')"
    echo "• pnpm:       $(with_nvm 'nvm use --silent default >/dev/null && pnpm --version' 2>/dev/null || echo 'No disponible')"
    echo "• yarn:       $(with_nvm 'nvm use --silent default >/dev/null && yarn --version' 2>/dev/null || echo 'No disponible')"
    echo "• Instaladas: $(with_nvm 'nvm ls --no-colors --no-alias 2>/dev/null' | tr -d ' *>-' | grep -E '^v' | paste -sd ' ' || true)"
    echo "================================================================="
}

# ------------------------------------------------------------------------------
# 3. INSTALACIÓN
# ------------------------------------------------------------------------------
install_deps() {
    echo "ℹ️ [1/4] Verificando dependencias de compilación (node-gyp)..."
    local missing=()
    for pkg in build-essential curl python3 ca-certificates; do
        dpkg -s "$pkg" &>/dev/null || missing+=("$pkg")
    done
    if [ ${#missing[@]} -gt 0 ]; then
        $SUDO apt-get update -qq
        $SUDO apt-get install -y "${missing[@]}"
    fi
    echo "  ✅ Dependencias listas."
}

install_nvm() {
    echo "ℹ️ [2/4] Verificando nvm..."
    if has_nvm; then
        echo "  ✅ nvm ya instalado en $NVM_DIR."
        return 0
    fi
    local version
    version=$(curl -fsSL --connect-timeout 5 https://api.github.com/repos/nvm-sh/nvm/releases/latest 2>/dev/null \
        | grep -Po '"tag_name":\s*"\Kv[0-9.]+' || true)
    version="${version:-$NVM_FALLBACK_VERSION}"
    TMP_INSTALLER=$(mktemp)
    chmod 644 "$TMP_INSTALLER"
    trap 'rm -f "${TMP_INSTALLER:-}"' EXIT
    echo "  ⬇️ Descargando nvm $version..."
    curl -fsSL --proto '=https' --tlsv1.2 "https://raw.githubusercontent.com/nvm-sh/nvm/${version}/install.sh" -o "$TMP_INSTALLER"
    run_as_user env PROFILE=/dev/null bash "$TMP_INSTALLER"
    echo "  ✅ nvm $version instalado."
}

install_node() {
    echo "ℹ️ [3/4] Instalando Node.js LTS..."
    with_nvm 'nvm install --lts && nvm alias default "lts/*"'
}

enable_corepack() {
    echo "ℹ️ [4/4] Habilitando Corepack (pnpm / yarn)..."
    # Node 25+ ya no incluye Corepack: se instala desde npm si falta
    with_nvm 'nvm use --silent default >/dev/null && { command -v corepack >/dev/null || npm install -g corepack; } && corepack enable' \
        || echo "  ⚠️ No se pudo habilitar Corepack (pnpm/yarn seguirán disponibles vía npm)."
}

# ------------------------------------------------------------------------------
# 4. ARGUMENTOS
# ------------------------------------------------------------------------------
case "${1:-}" in
    --status|-s|status)
        show_status
        ;;
    --help|-h|help)
        show_help
        ;;
    --update|-u|update)
        if ! has_nvm; then
            echo "❌ nvm no está instalado. Ejecuta primero: $0"
            exit 1
        fi
        echo "🔄 Instalando la última LTS y migrando paquetes globales..."
        with_nvm 'nvm install --lts --reinstall-packages-from=default && nvm alias default "lts/*"'
        enable_corepack
        show_status
        ;;
    "")
        echo "================================================================="
        echo "🟢 Instalando Node.js (LTS) vía nvm"
        echo "================================================================="
        install_deps
        install_nvm
        install_node
        enable_corepack
        echo ""
        show_status
        echo "ℹ️ Abre una terminal nueva para usar node, npm y nvm."
        ;;
    *)
        echo "❌ Opción no reconocida: $1"
        show_help
        exit 1
        ;;
esac
