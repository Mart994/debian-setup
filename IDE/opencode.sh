#!/usr/bin/env bash
# ==============================================================================
# opencode.sh - Instalador y Gestor de OpenCode AI CLI (instalador oficial)
# Sistema: Debian 13 (Trixie) | Escritorio: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Instalador oficial (https://opencode.ai/install) en ~/.opencode/bin, sin root.
# - Se ejecuta con --no-modify-path (no toca ~/.bashrc ni ~/.zshrc) y se enlaza en
#   ~/.local/bin/opencode, que ya está en el PATH vía Bash.Setup/environment.sh.
# - Comandos CLI: --status, --update, --version, --force, --uninstall, --help.
# ==============================================================================

set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

INSTALLER_URL="https://opencode.ai/install"
OPENCODE_DIR="$HOME/.opencode"
OPENCODE_BIN="$OPENCODE_DIR/bin/opencode"
LINK_PATH="$HOME/.local/bin/opencode"

if [[ "${EUID}" -eq 0 ]]; then
    echo -e "${RED}❌ Error:${NC} No ejecutar como root. OpenCode se instala en el home del usuario." >&2
    exit 1
fi

show_help() {
    echo -e "${BOLD}🤖 Gestor de OpenCode AI CLI (instalador oficial)${NC}

${BOLD}Uso:${NC}
  $0 [OPCIÓN]

${BOLD}Opciones:${NC}
  (sin argumentos)       Instala OpenCode si no está presente (idempotente).
  -v, --version <ver>    Instala una versión concreta (ej: --version 1.0.180).
  -f, --force            Reinstala la última versión aunque ya esté instalado.
  -u, --update           Actualiza OpenCode ('opencode upgrade').
  -s, --status           Muestra versión y rutas.
  -r, --uninstall        Elimina el binario y el enlace (conserva ~/.config/opencode).
  -h, --help             Muestra este mensaje de ayuda."
}

show_status() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🔍 ESTADO DE OPENCODE AI CLI${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    if [ -x "$OPENCODE_BIN" ]; then
        echo -e "• ${BOLD}Estado:${NC}     ${GREEN}✅ Instalado${NC} ($("$OPENCODE_BIN" --version 2>/dev/null | head -n1 || echo 'versión desconocida'))"
        echo -e "• ${BOLD}Binario:${NC}    $OPENCODE_BIN"
    else
        echo -e "• ${BOLD}Estado:${NC}     ${RED}❌ No instalado${NC}"
    fi
    if [ -L "$LINK_PATH" ] && [ -e "$LINK_PATH" ]; then
        echo -e "• ${BOLD}Comando:${NC}    ${GREEN}✅ $LINK_PATH${NC}"
    elif command -v opencode &>/dev/null; then
        echo -e "• ${BOLD}Comando:${NC}    ${GREEN}✅ En el PATH ($(command -v opencode))${NC}"
    else
        echo -e "• ${BOLD}Comando:${NC}    ${YELLOW}⚠️ Sin enlace en $LINK_PATH${NC}"
    fi
    if [ -e "$HOME/.local/share/mise/shims/opencode" ]; then
        echo -e "• ${BOLD}Mise:${NC}       ${YELLOW}⚠️ Queda una instalación antigua vía mise (mise uninstall opencode)${NC}"
    fi
    echo -e "${CYAN}=================================================================${NC}"
}

link_bin() {
    mkdir -p "$(dirname "$LINK_PATH")"
    ln -sf "$OPENCODE_BIN" "$LINK_PATH"
}

install_opencode() {
    local version="${1:-}"
    local force="${2:-false}"

    if [ -x "$OPENCODE_BIN" ] && [ "$force" != "true" ] && [ -z "$version" ]; then
        echo -e "${GREEN}✔${NC} OpenCode ya está instalado. Para actualizar: ${BOLD}$0 --update${NC}"
        link_bin
        show_status
        return 0
    fi

    TMP_INSTALLER=$(mktemp)
    trap 'rm -f "${TMP_INSTALLER:-}"' EXIT
    echo -e "${BLUE}⬇️ Descargando instalador oficial ($INSTALLER_URL)...${NC}"
    curl -fsSL --proto '=https' --tlsv1.2 --retry 3 "$INSTALLER_URL" -o "$TMP_INSTALLER"

    if [ -n "$version" ]; then
        bash "$TMP_INSTALLER" --no-modify-path --version "${version#v}"
    else
        bash "$TMP_INSTALLER" --no-modify-path
    fi
    link_bin
    echo ""
    show_status
}

update_opencode() {
    if [ ! -x "$OPENCODE_BIN" ]; then
        install_opencode
        return 0
    fi
    echo -e "${BLUE}🔄 Actualizando OpenCode...${NC}"
    "$OPENCODE_BIN" upgrade
    show_status
}

uninstall_opencode() {
    echo -e "${YELLOW}🗑️ Desinstalando OpenCode...${NC}"
    rm -f "$LINK_PATH"
    rm -rf -- "$OPENCODE_DIR/bin"
    rmdir "$OPENCODE_DIR" 2>/dev/null || true
    echo -e "${GREEN}✔${NC} OpenCode eliminado. Tu configuración en ~/.config/opencode y ~/.local/share/opencode se ha conservado."
}

ACTION="install"
TARGET_VERSION=""
FORCE="false"
while [ $# -gt 0 ]; do
    case "$1" in
        -h|--help|help)           show_help; exit 0 ;;
        -s|--status|status)       show_status; exit 0 ;;
        -u|--update|update)       ACTION="update"; shift ;;
        -r|--uninstall|uninstall) ACTION="uninstall"; shift ;;
        -i|--install|install)     ACTION="install"; shift ;;
        -f|--force)               FORCE="true"; shift ;;
        -v|--version)
            if [ -z "${2:-}" ]; then
                echo -e "${RED}❌ Error:${NC} Falta la versión tras $1." >&2
                exit 1
            fi
            TARGET_VERSION="$2"; shift 2 ;;
        *)
            echo -e "${RED}❌ Opción desconocida:${NC} $1" >&2
            show_help
            exit 1 ;;
    esac
done

case "$ACTION" in
    install)   install_opencode "$TARGET_VERSION" "$FORCE" ;;
    update)    update_opencode ;;
    uninstall) uninstall_opencode ;;
esac
