#!/usr/bin/env bash
# ==============================================================================
# docker.sh - Instalador y Gestor de Docker Engine (repositorio APT oficial)
# Sistema: Debian 13 (Trixie) | Escritorio: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características:
# - Repositorio oficial de Docker (deb822) firmado con su clave, según
#   https://docs.docker.com/engine/install/debian/
# - Paquetes: docker-ce, docker-ce-cli, containerd.io, buildx y compose (plugin).
# - Convive con Podman: el comando 'docker' pasa a ser Docker Engine (se retira el
#   paquete 'podman-docker', que entra en conflicto) y DOCKER_HOST deja de
#   apuntar al socket de Podman. 'podman' sigue funcionando igual.
# - Añade tu usuario al grupo 'docker' al instalar (usar docker sin sudo).
# - Comandos CLI: --status, --group, --update, --uninstall, --help.
# ==============================================================================

set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

GPG_KEY_URL="https://download.docker.com/linux/debian/gpg"
KEYRING_FILE="/etc/apt/keyrings/docker.asc"
SOURCES_FILE="/etc/apt/sources.list.d/docker.sources"
PACKAGES=(docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin)
CONFLICTING=(docker.io docker-doc docker-compose podman-docker)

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

run_as_user() {
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        sudo -u "$REAL_USER" env HOME="$USER_HOME" USER="$REAL_USER" "$@"
    else
        "$@"
    fi
}

is_installed() {
    dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"
}

show_help() {
    echo -e "${BOLD}🐳 Gestor de Docker Engine (APT oficial de Docker)${NC}

${BOLD}Uso:${NC}
  $0 [OPCIÓN]

${BOLD}Opciones:${NC}
  (sin argumentos)   Configura el repositorio, instala Docker Engine y añade tu usuario
                     al grupo 'docker' (idempotente).
  -g, --group        Solo añade tu usuario al grupo 'docker'.
  -u, --update       Actualiza los paquetes de Docker.
  -s, --status       Muestra versiones, servicio, grupo y DOCKER_HOST.
  -r, --uninstall    Desinstala Docker y su repositorio (conserva /var/lib/docker).
  -h, --help         Muestra este mensaje de ayuda.

${BOLD}Avisos:${NC}
  • Pertenecer al grupo 'docker' equivale a tener acceso de root en el equipo.
  • Los puertos publicados con 'docker run -p' se saltan las reglas de UFW
    (Docker gestiona iptables directamente). Usa '-p 127.0.0.1:PUERTO:PUERTO'
    para exponer servicios solo en local.
  • Convive con Podman: 'docker' usa Docker Engine y 'podman' sigue igual."
}

show_status() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🔍 ESTADO DE DOCKER ENGINE${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    if is_installed docker-ce; then
        echo -e "• ${BOLD}Docker Engine:${NC}  ${GREEN}✅ $(docker --version 2>/dev/null || dpkg-query -W -f='${Version}' docker-ce)${NC}"
        echo -e "• ${BOLD}Compose:${NC}        $(docker compose version 2>/dev/null || echo 'No disponible')"
        echo -e "• ${BOLD}Servicio:${NC}       $(systemctl is-active docker 2>/dev/null || echo 'desconocido') / $(systemctl is-enabled docker 2>/dev/null || echo 'desconocido')"
    else
        echo -e "• ${BOLD}Docker Engine:${NC}  ${RED}❌ No instalado${NC}"
    fi
    if id -nG "$REAL_USER" 2>/dev/null | tr ' ' '\n' | grep -qx docker; then
        echo -e "• ${BOLD}Grupo docker:${NC}   ${GREEN}✅ $REAL_USER es miembro${NC}"
    else
        echo -e "• ${BOLD}Grupo docker:${NC}   ${YELLOW}ℹ️ $REAL_USER no es miembro (usa sudo o '$0 --group')${NC}"
    fi
    if [ -f "$SOURCES_FILE" ]; then
        echo -e "• ${BOLD}Repositorio:${NC}    ${GREEN}✅ $SOURCES_FILE${NC}"
    else
        echo -e "• ${BOLD}Repositorio:${NC}    ${RED}❌ No configurado${NC}"
    fi
    if [[ "${DOCKER_HOST:-}" == *podman* ]]; then
        echo -e "• ${BOLD}DOCKER_HOST:${NC}    ${YELLOW}⚠️ Apunta a Podman ($DOCKER_HOST). Abre una terminal nueva o cierra sesión.${NC}"
    else
        echo -e "• ${BOLD}DOCKER_HOST:${NC}    ${DOCKER_HOST:-sin definir (usa Docker Engine)}"
    fi
    if command -v podman &>/dev/null; then
        echo -e "• ${BOLD}Podman:${NC}         ℹ️ También instalado ($(podman --version 2>/dev/null))"
    fi
    echo -e "${CYAN}=================================================================${NC}"
}

setup_repo() {
    if [ -f "$SOURCES_FILE" ] && [ -f "$KEYRING_FILE" ]; then
        return 0
    fi
    echo -e "${BLUE}ℹ️ Configurando repositorio oficial de Docker...${NC}"
    $SUDO apt-get update -qq
    $SUDO apt-get install -y ca-certificates curl
    $SUDO install -m 0755 -d /etc/apt/keyrings
    $SUDO curl -fsSL --proto '=https' "$GPG_KEY_URL" -o "$KEYRING_FILE"
    $SUDO chmod a+r "$KEYRING_FILE"

    local codename
    codename=$(. /etc/os-release && echo "${VERSION_CODENAME:-trixie}")
    cat <<EOF | $SUDO tee "$SOURCES_FILE" > /dev/null
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $codename
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: $KEYRING_FILE
EOF
    echo -e "${GREEN}✅ Repositorio configurado ($codename).${NC}"
}

remove_conflicts() {
    local found=()
    for pkg in "${CONFLICTING[@]}"; do
        is_installed "$pkg" && found+=("$pkg")
    done
    if [ ${#found[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️ Retirando paquetes que chocan con Docker Engine: ${found[*]}${NC}"
        $SUDO apt-get remove -y "${found[@]}"
    fi
}

# Hace que la integración de Podman deje de exportar DOCKER_HOST cuando Docker está instalado
neutralize_podman_docker_host() {
    local env_file="$USER_HOME/.config/environment.d/10-podman.conf"
    local changed=false f
    if [ -f "$env_file" ] && grep -q '^DOCKER_HOST=' "$env_file"; then
        run_as_user sed -i 's|^DOCKER_HOST=|# Desactivado por Docker/docker.sh: DOCKER_HOST=|' "$env_file"
        run_as_user systemctl --user unset-environment DOCKER_HOST 2>/dev/null || true
        changed=true
    fi
    for f in "$USER_HOME/.bashrc" "$USER_HOME/.zshrc" "$USER_HOME/.bashrc.d/podman.sh" "$USER_HOME/.zshrc.d/podman.zsh"; do
        [ -f "$f" ] || continue
        if grep -qE '^[[:space:]]*export DOCKER_HOST=.*podman' "$f"; then
            run_as_user sed -i -E 's|^([[:space:]]*)export (DOCKER_HOST=.*podman.*)$|\1[ -S /var/run/docker.sock ] \|\| export \2|' "$f"
            changed=true
        fi
    done
    if [ "$changed" = true ]; then
        echo -e "${BLUE}ℹ️ DOCKER_HOST de Podman desactivado mientras Docker esté instalado (cierra sesión para aplicarlo en KDE).${NC}"
    fi
}

install_docker() {
    echo -e "${CYAN}=================================================================${NC}"
    echo -e "${BOLD}🐳 INSTALADOR DE DOCKER ENGINE${NC}"
    echo -e "${CYAN}=================================================================${NC}"
    setup_repo
    if is_installed docker-ce; then
        echo -e "${GREEN}✔${NC} Docker Engine ya está instalado. Para actualizar: ${BOLD}$0 --update${NC}"
    else
        remove_conflicts
        $SUDO apt-get update -qq
        $SUDO apt-get install -y "${PACKAGES[@]}"
        $SUDO systemctl enable --now docker.service containerd.service
    fi
    neutralize_podman_docker_host
    add_group
    echo ""
    show_status

}

add_group() {
    if id -nG "$REAL_USER" 2>/dev/null | tr ' ' '\n' | grep -qx docker; then
        echo -e "${GREEN}✔${NC} $REAL_USER ya pertenece al grupo 'docker'."
        return 0
    fi
    $SUDO groupadd -f docker
    $SUDO usermod -aG docker "$REAL_USER"
    echo -e "${GREEN}✔${NC} $REAL_USER añadido al grupo 'docker'. Cierra sesión y vuelve a entrar para aplicarlo."
    echo -e "${YELLOW}⚠️ Recuerda:${NC} el grupo 'docker' da acceso equivalente a root."
}

update_docker() {
    setup_repo
    $SUDO apt-get update -qq
    $SUDO apt-get install --only-upgrade -y "${PACKAGES[@]}"
    show_status
}

uninstall_docker() {
    echo -e "${YELLOW}🗑️ Desinstalando Docker Engine...${NC}"
    $SUDO apt-get purge -y "${PACKAGES[@]}" docker-ce-rootless-extras 2>/dev/null || true
    $SUDO rm -f "$SOURCES_FILE" "$KEYRING_FILE"
    echo -e "${GREEN}✔${NC} Docker eliminado. Imágenes, contenedores y volúmenes siguen en /var/lib/docker y /var/lib/containerd."
    echo -e "   Para borrarlos: ${BOLD}sudo rm -rf /var/lib/docker /var/lib/containerd${NC}"
    if command -v podman &>/dev/null; then
        echo -e "   Para recuperar 'docker' → Podman: ${BOLD}just podman-setup${NC}"
    fi
}

case "${1:-}" in
    ""|-i|--install|install)   install_docker ;;
    -g|--group|group)          add_group ;;
    -u|--update|update)        update_docker ;;
    -s|--status|status)        show_status ;;
    -r|--uninstall|uninstall)  uninstall_docker ;;
    -h|--help|help)            show_help ;;
    *)
        echo -e "${RED}❌ Opción desconocida:${NC} $1" >&2
        show_help
        exit 1
        ;;
esac
