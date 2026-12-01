#!/usr/bin/env bash
# ==============================================================================
# menu.sh - Menú interactivo para las recetas de 'just'
# Uso: ./menu.sh  (o 'just menu')
# ==============================================================================

set -uo pipefail

cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" || exit 1

BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

if ! command -v just &>/dev/null; then
    echo -e "${RED}❌ 'just' no está instalado.${NC} Instálalo con: ${BOLD}sudo apt install just${NC}"
    exit 1
fi

# Cada entrada: "Texto del menú|receta de just"
MAIN_MENU=(
    "Setup completo (todo el entorno)|setup-all"
    "Post-instalación (sistema base AMD/Intel)|post-install"
    "Seguridad y firewall|@seguridad"
    "Sistema y rendimiento|@sistema"
    "Terminal y shell|@terminal"
    "Aplicaciones (Flatpak, Firefox)|@apps"
    "IDEs y asistentes de IA|@ides"
    "Lenguajes de programación|@lenguajes"
    "Git|@git"
    "Contenedores (Podman, Docker)|@contenedores"
    "Virtualización y Cockpit|@virtualizacion"
    "Estado general del sistema|status"
)
SUB_seguridad=(
    "Configurar UFW y red segura|security"
    "Abrir puertos de desarrollo (3000, 5173, 8000, 8080)|dev-ports"
    "Ver estado|security-status"
)
SUB_sistema=(
    "Actualizar el sistema (APT)|update"
    "Optimizaciones de rendimiento|tuning"
    "ZRAM (swap comprimida)|zram"
    "Ajustes de KDE Plasma (Dolphin, Ctrl+Alt+T)|kde-setup"
    "Multimedia (códecs, VA-API)|multimedia"
    "Quitar KMail, Akonadi y KDE PIM|remove-kdepim"
    "Quitar KDE PIM + datos de usuario + bloqueo APT|remove-kdepim-all"
    "Ver estado de rendimiento|tuning-status"
    "Ver estado de KDE|kde-status"
    "Ver estado multimedia|multimedia-status"
    "Ver estado de KDE PIM|kdepim-status"
)
SUB_terminal=(
    "Herramientas de terminal (eza, bat, fzf...)|shell"
    "Zsh|zsh"
    "Zsh como shell predeterminada|zsh-default"
    "Nerd Fonts|fonts"
    "Fastfetch|fastfetch"
    "Kitty|kitty"
    "Ver estado de herramientas|shell-status"
    "Ver estado de Zsh|zsh-status"
    "Ver estado de Kitty|kitty-status"
)
SUB_apps=(
    "Flatpak y Flathub|flatpak"
    "Actualizar Flatpak|flatpak-update"
    "Limpiar Flatpak|flatpak-clean"
    "Firefox (.deb de Mozilla)|firefox"
    "Ver estado de Flatpak|flatpak-status"
    "Ver estado de Firefox|firefox-status"
)
SUB_ides=(
    "Todos (VS Code, Zed, Claude Code, OpenCode)|ides"
    "VS Code|vscode"
    "Zed|zed"
    "Claude Code|claude"
    "OpenCode|opencode"
    "Ver estado|ides-status"
)
SUB_lenguajes=(
    "Todos (Node, Python, Rust, Java)|languages"
    "Node.js LTS (nvm)|node"
    "Python + uv|python"
    "Rust|rust"
    "Java (OpenJDK)|java"
    "Ver estado|languages-status"
)
SUB_git=(
    "Git, Delta, Lazygit y GitHub CLI|git-setup"
    "Ver estado|git-status"
)
SUB_contenedores=(
    "Podman rootless + Quadlets|podman-setup"
    "Docker Engine|docker"
    "Ver estado de Podman|podman-status"
    "Ver estado de Docker|docker-status"
)
SUB_virtualizacion=(
    "KVM/QEMU y Libvirt|virtualization"
    "Cockpit (administración web)|cockpit"
    "Abrir Cockpit en el navegador|cockpit-open"
    "Ver estado de virtualización|virtualization-status"
    "Ver estado de Cockpit|cockpit-status"
)

pause() {
    echo ""
    read -rp "Presioná Enter para volver al menú..." _
}

run_recipe() {
    local recipe="$1" label="$2"
    local warning=""
    case "$recipe" in
        setup-all)         warning="Esto instala y configura todo el entorno." ;;
        remove-kdepim)     warning="Esto desinstala KMail, Akonadi y las apps de KDE PIM." ;;
        remove-kdepim-all) warning="Esto desinstala KDE PIM y BORRA sus datos de usuario (correo local, calendarios, contactos)." ;;
    esac
    if [ -n "$warning" ]; then
        read -rp "⚠️  ${warning} ¿Continuar? [s/N]: " ok
        [[ "$ok" =~ ^[sSyY]$ ]] || return 0
    fi
    clear
    echo -e "${CYAN}▶ ${label}${NC} ${BOLD}(just ${recipe})${NC}\n"
    if just "$recipe"; then
        echo -e "\n${GREEN}✅ Terminado: ${label}${NC}"
    else
        echo -e "\n${RED}❌ Falló: ${label} (código $?)${NC}"
    fi
    pause
}

# show_menu <título> <texto para 0> <entradas...>; deja la elección en CHOICE
show_menu() {
    local title="$1" zero="$2"; shift 2
    local items=("$@") i
    clear
    echo -e "${BOLD}${CYAN}=== ${title} ===${NC}"
    echo "Seleccione una opción:"
    echo ""
    for i in "${!items[@]}"; do
        printf "  %2d) %s\n" "$((i + 1))" "${items[$i]%%|*}"
    done
    echo ""
    printf "   0) %s\n\n" "$zero"
    read -rp "Opción: " CHOICE
}

submenu() {
    local name="$1" title="$2"
    local -n entries="SUB_${name}"
    while true; do
        show_menu "$title" "Volver" "${entries[@]}"
        [ "$CHOICE" = "0" ] && return 0
        if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ] && [ "$CHOICE" -le "${#entries[@]}" ]; then
            local entry="${entries[$((CHOICE - 1))]}"
            run_recipe "${entry##*|}" "${entry%%|*}"
        else
            echo -e "${YELLOW}Opción no válida.${NC}"; sleep 1
        fi
    done
}

while true; do
    show_menu "Menú principal" "Salir" "${MAIN_MENU[@]}"
    case "$CHOICE" in
        0|q|Q) clear; exit 0 ;;
    esac
    if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ] && [ "$CHOICE" -le "${#MAIN_MENU[@]}" ]; then
        entry="${MAIN_MENU[$((CHOICE - 1))]}"
        target="${entry##*|}"
        if [[ "$target" == @* ]]; then
            submenu "${target#@}" "${entry%%|*}"
        else
            run_recipe "$target" "${entry%%|*}"
        fi
    else
        echo -e "${YELLOW}Opción no válida.${NC}"; sleep 1
    fi
done
