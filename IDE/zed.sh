#!/usr/bin/env bash
# ==============================================================================
# zed.sh - Instalador y Gestor de Zed
# Sistema: Debian 13 (Trixie) | Escritorio: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Script de instalación oficial publicado en https://zed.dev/docs/linux
# - Actualizaciones automáticas dentro del programa.
# - Zed se instala en el home del usuario (~/.local/zed.app, ~/.local/bin/zed).
# - El PATH de ~/.local/bin lo gestiona Bash.Setup/environment.sh (bash y zsh).
# - Comandos CLI: --status, --preview, --uninstall, --help.
# ==============================================================================

set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

ZED_APP_DIR="$HOME/.local/zed.app"
ZED_PREVIEW_APP_DIR="$HOME/.local/zed-preview.app"
ZED_BIN_LINK="$HOME/.local/bin/zed"
ZED_DESKTOP_FILE="$HOME/.local/share/applications/dev.zed.Zed.desktop"

if [[ "${EUID}" -eq 0 ]]; then
    echo "No ejecutar como root. Zed se instala en el home del usuario." >&2
    exit 1
fi

show_help() {
    echo -e "${BOLD}⚡ Gestor de Zed (instalador oficial)${NC}

${BOLD}Uso:${NC}
  $0 [OPCIÓN]

${BOLD}Opciones:${NC}
  (sin argumentos)   Instala Zed estable (si ya está instalado, no hace nada).
  -f, --force        Reinstala Zed estable aunque ya esté instalado.
  -p, --preview      Instala el canal Preview (recibe novedades ~1 semana antes).
  -s, --status       Muestra versión, rutas e integración con el escritorio.
  -r, --uninstall    Desinstala Zed con 'zed --uninstall' (pregunta si conservar preferencias).
  -h, --help         Muestra este mensaje de ayuda.

${BOLD}Nota:${NC} Zed se actualiza solo desde la propia aplicación."
}

find_zed_bin() {
    if [ -x "$ZED_APP_DIR/bin/zed" ]; then
        echo "$ZED_APP_DIR/bin/zed"
    elif [ -x "$ZED_PREVIEW_APP_DIR/bin/zed" ]; then
        echo "$ZED_PREVIEW_APP_DIR/bin/zed"
    else
        echo ""
    fi
}

show_status() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🔍 ESTADO DE ZED${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    local bin
    bin=$(find_zed_bin)
    if [ -n "$bin" ]; then
        echo -e "• ${BOLD}Estado:${NC}        ${GREEN}✅ Instalado${NC} ($("$bin" --version 2>/dev/null | head -n1 || echo 'versión desconocida'))"
        echo -e "• ${BOLD}Aplicación:${NC}    ${bin%/bin/zed}"
    else
        echo -e "• ${BOLD}Estado:${NC}        ${RED}❌ No instalado${NC}"
    fi
    if [ -L "$ZED_BIN_LINK" ] && [ -e "$ZED_BIN_LINK" ]; then
        echo -e "• ${BOLD}Comando:${NC}       ${GREEN}✅ $ZED_BIN_LINK${NC}"
    elif [ -L "$ZED_BIN_LINK" ]; then
        echo -e "• ${BOLD}Comando:${NC}       ${YELLOW}⚠️ Enlace roto ($ZED_BIN_LINK)${NC}"
    else
        echo -e "• ${BOLD}Comando:${NC}       ${RED}❌ Sin enlace en $ZED_BIN_LINK${NC}"
    fi
    if [ -f "$ZED_DESKTOP_FILE" ]; then
        echo -e "• ${BOLD}Menú de apps:${NC}  ${GREEN}✅ $ZED_DESKTOP_FILE${NC}"
    else
        echo -e "• ${BOLD}Menú de apps:${NC}  ${YELLOW}⚠️ Sin acceso directo${NC}"
    fi
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo -e "• ${BOLD}PATH:${NC}          ${YELLOW}⚠️ ~/.local/bin no está en el PATH (ejecuta 'just shell')${NC}"
    fi
    echo -e "${CYAN}=================================================================${NC}"
}

install_zed() {
    local channel="${1:-stable}"
    local force="${2:-false}"

    if [ "$channel" = "stable" ] && [ -x "$ZED_APP_DIR/bin/zed" ] && [ "$force" != "true" ]; then
        echo -e "${GREEN}✔${NC} Zed ya está instalado. Se actualiza solo desde la aplicación (o usa ${BOLD}$0 --force${NC})."
        show_status
        return 0
    fi

    echo -e "${BLUE}⬇️ Instalando Zed ($channel)...${NC}"
    # Comandos tal cual los publica https://zed.dev/docs/linux
    if [ "$channel" = "preview" ]; then
        curl -f https://zed.dev/install.sh | ZED_CHANNEL=preview sh
    else
        curl -f https://zed.dev/install.sh | sh
    fi

    echo ""
    show_status
    echo -e "${CYAN}ℹ️${NC} Abre una terminal nueva y ejecuta: ${BOLD}zed${NC}"
}

uninstall_zed() {
    local bin
    bin=$(find_zed_bin)
    if [ -z "$bin" ]; then
        echo -e "${YELLOW}⚠️ Zed no está instalado en $ZED_APP_DIR.${NC}"
        return 0
    fi
    echo -e "${YELLOW}🗑️ Desinstalando Zed ($bin --uninstall)...${NC}"
    "$bin" --uninstall
}

case "${1:-}" in
    ""|-i|--install|install)    install_zed stable false ;;
    -f|--force)                 install_zed stable true ;;
    -p|--preview|preview)       install_zed preview true ;;
    -s|--status|status)         show_status ;;
    -r|--uninstall|uninstall)   uninstall_zed ;;
    -h|--help|help)             show_help ;;
    *)
        echo -e "${RED}❌ Opción desconocida:${NC} $1" >&2
        show_help
        exit 1
        ;;
esac
