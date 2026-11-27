#!/usr/bin/env bash
# ==============================================================================
# claude.sh - Instalador y Gestor de Claude Code (instalador nativo oficial)
# Sistema: Debian 13 (Trixie) | Escritorio: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Instalación 100% rootless en ~/.local/bin/claude con el instalador nativo
#   oficial de Anthropic (se actualiza solo en segundo plano).
# - El instalador se descarga a un archivo temporal y se ejecuta como el usuario
#   real, nunca como root (aunque el script se lance con sudo).
# - Canal o versión opcional: stable, latest o una versión concreta (ej: 2.1.0).
# - Comandos CLI: --status, --update, --uninstall, --help.
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 1. CONSTANTES Y DETECCIÓN DE USUARIO
# ------------------------------------------------------------------------------
INSTALLER_URL="https://claude.ai/install.sh"

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    REAL_USER="$SUDO_USER"
    USER_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_USER="${USER:-$(id -un)}"
    USER_HOME="${HOME:-/home/$REAL_USER}"
fi

LOCAL_BIN_DIR="$USER_HOME/.local/bin"
CLAUDE_BIN="$LOCAL_BIN_DIR/claude"
CLAUDE_DATA_DIR="$USER_HOME/.local/share/claude"

run_as_user() {
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        sudo -u "$REAL_USER" env HOME="$USER_HOME" USER="$REAL_USER" \
            PATH="$LOCAL_BIN_DIR:/usr/local/bin:/usr/bin:/bin" "$@"
    else
        env PATH="$LOCAL_BIN_DIR:$PATH" "$@"
    fi
}

if [ "$EUID" -eq 0 ] && { [ -z "${SUDO_USER:-}" ] || [ "$SUDO_USER" = "root" ]; }; then
    echo -e "${RED}❌ Error:${NC} Claude Code se instala por usuario. Ejecuta este script sin sudo como tu usuario normal." >&2
    exit 1
fi

get_version() {
    if [ -x "$CLAUDE_BIN" ]; then
        run_as_user "$CLAUDE_BIN" --version 2>/dev/null | head -n1 || echo "Desconocida"
    else
        echo "No instalado"
    fi
}

show_help() {
    echo -e "${BOLD}🤖 Gestor de Claude Code (instalador nativo oficial)${NC}

${BOLD}Uso:${NC}
  $0 [OPCIÓN] [stable|latest|VERSIÓN]

${BOLD}Opciones:${NC}
  (sin argumentos)       Instala Claude Code si no está presente (idempotente).
  -f, --force [canal]    Reinstala aunque ya esté instalado (canal: stable, latest o versión).
  -u, --update           Actualiza Claude Code a la última versión ('claude update').
  -s, --status           Muestra versión, binario y estado del PATH.
  -r, --uninstall        Elimina el binario y las versiones descargadas.
  -h, --help             Muestra este mensaje de ayuda.

${BOLD}Notas:${NC}
  • No requiere sudo. Instala en $CLAUDE_BIN.
  • Tu configuración (~/.claude y ~/.claude.json) nunca se borra."
}

show_status() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🔍 ESTADO DE CLAUDE CODE${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    if [ -x "$CLAUDE_BIN" ]; then
        echo -e "• ${BOLD}Estado:${NC}           ${GREEN}✅ Instalado${NC} ($(get_version))"
        echo -e "• ${BOLD}Binario:${NC}          $CLAUDE_BIN"
    else
        echo -e "• ${BOLD}Estado:${NC}           ${RED}❌ No instalado${NC}"
    fi

    local other
    other=$(command -v -a claude 2>/dev/null | grep -vx "$CLAUDE_BIN" | head -n1 || true)
    if [ -n "$other" ]; then
        echo -e "• ${BOLD}Otra instalación:${NC} ${YELLOW}⚠️ $other (p. ej. npm global; puede causar conflictos)${NC}"
    fi

    if [[ ":$PATH:" == *":$LOCAL_BIN_DIR:"* ]]; then
        echo -e "• ${BOLD}PATH:${NC}             ${GREEN}✅ $LOCAL_BIN_DIR incluido${NC}"
    else
        echo -e "• ${BOLD}PATH:${NC}             ${YELLOW}⚠️ $LOCAL_BIN_DIR no está en el PATH de esta sesión${NC}"
    fi
    echo -e "${CYAN}=================================================================${NC}"
}

# ------------------------------------------------------------------------------
# 2. INSTALACIÓN, ACTUALIZACIÓN Y DESINSTALACIÓN
# ------------------------------------------------------------------------------
install_claude() {
    local channel="${1:-}"
    local force="${2:-false}"

    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🤖 INSTALADOR DE CLAUDE CODE${NC}"
    echo -e "${CYAN}=================================================================${NC}"

    if [ -x "$CLAUDE_BIN" ] && [ "$force" != "true" ]; then
        echo -e "${GREEN}✔${NC} Claude Code ya está instalado ($(get_version)). Para actualizar: ${BOLD}$0 --update${NC}"
        echo ""
        show_status
        return 0
    fi

    if ! command -v curl &>/dev/null; then
        echo -e "${RED}❌ Error:${NC} 'curl' no está instalado (sudo apt-get install -y curl)." >&2
        exit 1
    fi

    TMP_INSTALLER=$(mktemp)
    chmod 644 "$TMP_INSTALLER"
    trap 'rm -f "${TMP_INSTALLER:-}"' EXIT

    echo -e "${BLUE}⬇️ Descargando instalador oficial ($INSTALLER_URL)...${NC}"
    curl -fsSL --proto '=https' --tlsv1.2 --retry 3 "$INSTALLER_URL" -o "$TMP_INSTALLER"
    if [ ! -s "$TMP_INSTALLER" ]; then
        echo -e "${RED}❌ Error:${NC} El instalador descargado está vacío." >&2
        exit 1
    fi

    echo -e "${BLUE}⚙️ Ejecutando instalador como '$REAL_USER'...${NC}"
    if [ -n "$channel" ]; then
        run_as_user bash "$TMP_INSTALLER" "$channel"
    else
        run_as_user bash "$TMP_INSTALLER"
    fi

    echo ""
    show_status
    echo -e "${CYAN}ℹ️${NC} Ejecuta ${BOLD}claude${NC} en una terminal para iniciar sesión."
}

update_claude() {
    if [ ! -x "$CLAUDE_BIN" ]; then
        echo -e "${YELLOW}⚠️ Claude Code no está instalado; instalando...${NC}"
        install_claude
        return 0
    fi
    echo -e "${BLUE}🔄 Actualizando Claude Code...${NC}"
    run_as_user "$CLAUDE_BIN" update
    show_status
}

uninstall_claude() {
    echo -e "${YELLOW}🗑️ Desinstalando Claude Code...${NC}"
    run_as_user rm -f "$CLAUDE_BIN"
    if [ -d "$CLAUDE_DATA_DIR" ]; then
        run_as_user rm -rf -- "$CLAUDE_DATA_DIR"
    fi
    echo -e "${GREEN}✔${NC} Claude Code eliminado. Tu configuración en ~/.claude y ~/.claude.json se ha conservado."
}

# ------------------------------------------------------------------------------
# 3. ARGUMENTOS
# ------------------------------------------------------------------------------
case "${1:-}" in
    ""|-i|--install|install)    install_claude "${2:-}" "false" ;;
    -f|--force)                 install_claude "${2:-}" "true" ;;
    -u|--update|update)         update_claude ;;
    -s|--status|status)         show_status ;;
    -r|--uninstall|uninstall)   uninstall_claude ;;
    -h|--help|help)             show_help ;;
    *)
        echo -e "${RED}❌ Opción desconocida:${NC} $1" >&2
        show_help
        exit 1
        ;;
esac
