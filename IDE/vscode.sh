#!/usr/bin/env bash
# ==============================================================================
# vscode.sh - Instalador y Gestor de Visual Studio Code (repositorio APT oficial)
# Sistema: Debian 13 (Trixie) | Escritorio: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Repositorio APT oficial de Microsoft en formato deb822, firmado con su clave.
# - Usa las mismas rutas que la documentación oficial (vscode.sources +
#   /usr/share/keyrings/microsoft.gpg) para que el paquete 'code' no duplique
#   el repositorio en su postinst.
# - Actualizaciones automáticas junto con el resto del sistema (apt upgrade).
# - Comandos CLI: --status, --update, --uninstall, --help.
# ==============================================================================

set -euo pipefail

# ------------------------------------------------------------------------------
# 1. CONSTANTES
# ------------------------------------------------------------------------------
GPG_KEY_URL="https://packages.microsoft.com/keys/microsoft.asc"
KEYRING_FILE="/usr/share/keyrings/microsoft.gpg"
SOURCES_FILE="/etc/apt/sources.list.d/vscode.sources"
LEGACY_SOURCES_FILE="/etc/apt/sources.list.d/vscode.list"
PACKAGE_NAME="code"

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

if [ "$EUID" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

require_root() {
    if [ "$EUID" -ne 0 ] && ! command -v sudo &>/dev/null; then
        echo -e "${RED}❌ Error:${NC} Esta operación requiere privilegios de administrador ('sudo')." >&2
        exit 1
    fi
}

is_installed() {
    dpkg-query -W -f='${Status}' "$PACKAGE_NAME" 2>/dev/null | grep -q "install ok installed"
}

get_version() {
    dpkg-query -W -f='${Version}' "$PACKAGE_NAME" 2>/dev/null || echo "No instalado"
}

show_help() {
    echo -e "${BOLD}🧩 Gestor de Visual Studio Code (APT oficial de Microsoft)${NC}

${BOLD}Uso:${NC}
  $0 [OPCIÓN]

${BOLD}Opciones:${NC}
  (sin argumentos)   Configura el repositorio oficial e instala VS Code (idempotente).
  -u, --update       Actualiza VS Code a la última versión del repositorio.
  -s, --status       Muestra versión instalada y estado del repositorio.
  -r, --uninstall    Desinstala VS Code y elimina el repositorio y la clave.
  -h, --help         Muestra este mensaje de ayuda.

${BOLD}Nota:${NC} la configuración de usuario (~/.config/Code, ~/.vscode) se conserva siempre."
}

show_status() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🔍 ESTADO DE VISUAL STUDIO CODE${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    if is_installed; then
        echo -e "• ${BOLD}Paquete '$PACKAGE_NAME':${NC}     ${GREEN}✅ Instalado${NC} ($(get_version))"
    else
        echo -e "• ${BOLD}Paquete '$PACKAGE_NAME':${NC}     ${RED}❌ No instalado${NC}"
    fi
    if [ -f "$SOURCES_FILE" ]; then
        echo -e "• ${BOLD}Repositorio APT:${NC}    ${GREEN}✅ $SOURCES_FILE${NC}"
    elif [ -f "$LEGACY_SOURCES_FILE" ]; then
        echo -e "• ${BOLD}Repositorio APT:${NC}    ${YELLOW}⚠️ Formato antiguo ($LEGACY_SOURCES_FILE)${NC}"
    else
        echo -e "• ${BOLD}Repositorio APT:${NC}    ${RED}❌ No configurado${NC}"
    fi
    if [ -f "$KEYRING_FILE" ]; then
        echo -e "• ${BOLD}Clave GPG:${NC}          ${GREEN}✅ $KEYRING_FILE${NC}"
    else
        echo -e "• ${BOLD}Clave GPG:${NC}          ${RED}❌ Ausente${NC}"
    fi
    echo -e "${CYAN}=================================================================${NC}"
}

# ------------------------------------------------------------------------------
# 2. REPOSITORIO, INSTALACIÓN Y DESINSTALACIÓN
# ------------------------------------------------------------------------------
setup_repo() {
    require_root
    if [ -f "$SOURCES_FILE" ] && [ -f "$KEYRING_FILE" ]; then
        return 0
    fi

    echo -e "${BLUE}ℹ️ Configurando repositorio oficial de Microsoft para VS Code...${NC}"
    for pkg in curl gpg ca-certificates; do
        if ! dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
            $SUDO apt-get update -qq
            $SUDO apt-get install -y curl gpg ca-certificates
            break
        fi
    done

    if [ ! -f "$KEYRING_FILE" ]; then
        local tmp_key
        tmp_key=$(mktemp)
        curl -fsSL --proto '=https' "$GPG_KEY_URL" -o "$tmp_key"
        gpg --dearmor < "$tmp_key" | $SUDO tee "$KEYRING_FILE" > /dev/null
        rm -f "$tmp_key"
        $SUDO chmod 644 "$KEYRING_FILE"
    fi

    # Evita que el postinst del paquete vuelva a añadir el repo por su cuenta
    echo "code code/add-microsoft-repo boolean true" | $SUDO debconf-set-selections

    $SUDO rm -f "$LEGACY_SOURCES_FILE"
    cat <<EOF | $SUDO tee "$SOURCES_FILE" > /dev/null
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: $KEYRING_FILE
EOF
    $SUDO chmod 644 "$SOURCES_FILE"
    echo -e "${GREEN}✅ Repositorio configurado.${NC}"
}

install_vscode() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🧩 INSTALADOR DE VISUAL STUDIO CODE${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    setup_repo
    if is_installed; then
        echo -e "${GREEN}✔${NC} VS Code ya está instalado ($(get_version)). Para actualizar: ${BOLD}$0 --update${NC}"
    else
        echo -e "${BLUE}⬇️ Instalando VS Code vía APT...${NC}"
        $SUDO apt-get update -qq
        $SUDO apt-get install -y "$PACKAGE_NAME"
    fi
    echo ""
    show_status
}

update_vscode() {
    setup_repo
    echo -e "${BLUE}🔄 Actualizando VS Code vía APT...${NC}"
    $SUDO apt-get update -qq
    $SUDO apt-get install --only-upgrade -y "$PACKAGE_NAME"
    show_status
}

uninstall_vscode() {
    require_root
    echo -e "${YELLOW}🗑️ Desinstalando VS Code y su repositorio...${NC}"
    if is_installed; then
        $SUDO apt-get purge -y "$PACKAGE_NAME"
    fi
    $SUDO rm -f "$SOURCES_FILE" "$LEGACY_SOURCES_FILE"
    # La clave de Microsoft puede usarla otro repositorio (p. ej. Edge); solo se borra si nadie más la referencia
    if ! grep -rqs "$KEYRING_FILE" /etc/apt/sources.list /etc/apt/sources.list.d/; then
        $SUDO rm -f "$KEYRING_FILE"
    fi
    echo -e "${GREEN}✔${NC} VS Code eliminado. Tu configuración en ~/.config/Code y ~/.vscode se ha conservado."
}

# ------------------------------------------------------------------------------
# 3. ARGUMENTOS
# ------------------------------------------------------------------------------
case "${1:-}" in
    "")                         install_vscode ;;
    -i|--install|install)       install_vscode ;;
    -u|--update|update)         update_vscode ;;
    -s|--status|status)         show_status ;;
    -r|--uninstall|uninstall)   uninstall_vscode ;;
    -h|--help|help)             show_help ;;
    *)
        echo -e "${RED}❌ Opción desconocida:${NC} $1" >&2
        show_help
        exit 1
        ;;
esac
