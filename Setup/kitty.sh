#!/usr/bin/env bash
# ==============================================================================
# kitty.sh - Instalación y Configuración de Kitty Terminal para Debian 13
# Entorno: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características configuradas:
# - Configuración y tema desplegados desde Kitty/ del repositorio
# - Opacidad 75% con desenfoque (blur 50) nativo en Wayland / KWin
# - JetBrainsMono Nerd Font Mono con ligaduras
# - Pestañas estilo "fade", clic derecho pega, campana activa
# - Historial de 10000 líneas, atajos de pestañas y tamaño de letra
# - Respaldo con fecha de la configuración previa si cambia
# - Integración con Dolphin (KIO Servicemenus) y atajo global KDE Ctrl+Alt+T
# ==============================================================================

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
    if ! command -v sudo &> /dev/null; then
        echo "❌ Error: 'sudo' no está disponible."
        exit 1
    fi
    SUDO="sudo"
else
    SUDO=""
fi

# Detectar usuario real en caso de ejecución con sudo
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    REAL_USER="$SUDO_USER"
    USER_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_USER="${USER:-$(id -un)}"
    USER_HOME="${HOME:-/home/$REAL_USER}"
fi

REAL_UID=$(id -u "$REAL_USER" 2>/dev/null || echo "1000")

run_as_user() {
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        sudo -u "$REAL_USER" env \
            HOME="$USER_HOME" \
            USER="$REAL_USER" \
            XDG_RUNTIME_DIR="/run/user/$REAL_UID" \
            DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$REAL_UID/bus}" \
            "$@"
    else
        "$@"
    fi
}

show_help() {
    cat <<EOF
🐱 Configuración de Kitty Terminal - Debian 13 (KDE Plasma 6 Wayland)

Uso:
  $0 [OPCIÓN]

Opciones:
    (sin argumentos)      Instala Kitty vía APT, despliega la configuración de Kitty/ del repo
                         y configura la integración con KDE Plasma 6 (atajo Ctrl+Alt+T y Dolphin).
  --config-only         Aplica la configuración de Kitty e integración KDE sin ejecutar APT.
  --status, -s          Muestra el estado de instalación de Kitty, fuentes e integración en KDE.
  --help, -h            Muestra este mensaje de ayuda.

Características aplicadas:
  • Tema:             Tomorrow Night Eighties (current-theme.conf, fondo #2c2c2c).
  • Tipografía:       JetBrainsMono Nerd Font Mono (ligaduras activas).
  • Efectos Wayland:  Opacidad 75% con desenfoque (blur 50).
  • Pestañas:         Estilo fade; Ctrl+Shift+T abre una pestaña en la misma carpeta.
  • Integración KDE:  Terminal predeterminada, atajo global Ctrl+Alt+T y menú contextual en Dolphin.
  • Respaldo:         Si ya hay configuración distinta se guarda como *.bak.FECHA.
EOF
}

show_status() {
    local kde_term=""
    if command -v kreadconfig6 &>/dev/null; then
        kde_term=$(run_as_user kreadconfig6 --file kdeglobals --group General --key TerminalApplication 2>/dev/null || true)
    fi

    echo "================================================================="
    echo "🔍 ESTADO DE KITTY TERMINAL - DEBIAN 13 (KDE PLASMA 6)"
    echo "================================================================="
    echo "• Kitty instalado:          $(if command -v kitty &>/dev/null; then echo "✅ Kitty ($(kitty --version 2>/dev/null | awk '{print $2}'))"; else echo "❌ No instalado"; fi)"
    echo "• JetBrainsMono Nerd Font:  $(if [ -n "$(fc-list 'JetBrainsMono Nerd Font' 2>/dev/null | grep -i 'JetBrainsMono' || true)" ]; then echo "✅ Disponible"; else echo "⚠️ No detectada (se usará fallback)"; fi)"
    echo "• Configuración kitty.conf: $(if [ -f "$USER_HOME/.config/kitty/kitty.conf" ]; then echo "✅ Presente ($USER_HOME/.config/kitty/kitty.conf)"; else echo "❌ No presente"; fi)"
    echo "• Terminal KDE Plasma 6:    $(if [ "$kde_term" = "kitty" ]; then echo "✅ Kitty (predeterminada)"; else echo "ℹ️ ${kde_term:-Otra o por defecto}"; fi)"
    echo "• Atajo KDE (Ctrl+Alt+T):   $(if grep -qi "Ctrl+Alt+T" "$USER_HOME/.config/kglobalshortcutsrc" 2>/dev/null; then echo "✅ Configurado"; else echo "❌ No configurado"; fi)"
    echo "• KIO Servicemenu Dolphin:  $(if [ -f "$USER_HOME/.local/share/kio/servicemenus/open-in-kitty.desktop" ]; then echo "✅ Instalado (Abrir en Kitty)"; else echo "❌ No instalado"; fi)"
    echo "================================================================="
}

NO_INSTALL=false

case "${1:-}" in
    --status|-s|status)
        show_status
        exit 0
        ;;
    --help|-h|help)
        show_help
        exit 0
        ;;
    --config-only|--no-install)
        NO_INSTALL=true
        ;;
    "")
        ;;
    *)
        echo "❌ Opción no reconocida: $1"
        show_help
        exit 1
        ;;
esac

echo "==========================================================="
echo "🐱 INICIANDO CONFIGURACIÓN DE KITTY TERMINAL EN KDE PLASMA 6"
echo "==========================================================="

# 1. Instalar Kitty y dependencias
if [ "$NO_INSTALL" = false ]; then
    echo "📦 [1/4] Instalando Kitty Terminal vía APT..."
    if ! command -v kitty &>/dev/null; then
        export DEBIAN_FRONTEND=noninteractive
        $SUDO apt-get update -qq
        $SUDO apt-get install -y kitty
    else
        echo "   ✅ Kitty ya está instalado en el sistema ($(kitty --version 2>/dev/null | awk '{print $2}'))."
    fi
else
    echo "⏭️ [1/4] Omitiendo instalación APT (--config-only)."
fi

# 2. Crear directorios y respaldar configuración previa si existe
echo "⚙️ [2/4] Preparando directorios de configuración..."
run_as_user mkdir -p "$USER_HOME/.config/kitty"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
KITTY_DOTFILES_DIR="$WORKSPACE_ROOT/Kitty"
KITTY_DIR="$USER_HOME/.config/kitty"
STAMP=$(date +%Y%m%d-%H%M%S)

# Escribe un archivo de configuración; si ya existe con otro contenido, lo respalda
write_config() {
    local dest="$1" tmp
    tmp=$(mktemp)
    cat > "$tmp"
    if [ -f "$dest" ] && ! cmp -s "$tmp" "$dest"; then
        run_as_user cp "$dest" "$dest.bak.$STAMP"
        echo "   💾 Respaldo: $dest.bak.$STAMP"
    fi
    if [ -f "$dest" ] && cmp -s "$tmp" "$dest"; then
        echo "   ✅ Sin cambios: $dest"
    else
        run_as_user tee "$dest" < "$tmp" > /dev/null
        echo "   ✅ Escrito: $dest"
    fi
    rm -f "$tmp"
}

write_repo_config() {
    local src="$1" dest="$2"
    write_config "$dest" < "$src"
}

# 3. Desplegar kitty.conf y temas desde Kitty/
echo "🎨 [3/4] Desplegando configuración de Kitty..."
if [ ! -d "$KITTY_DOTFILES_DIR" ]; then
    echo "❌ Error: no se encontraron los archivos de Kitty en $KITTY_DOTFILES_DIR"
    exit 1
fi

write_repo_config "$KITTY_DOTFILES_DIR/kitty.conf" "$KITTY_DIR/kitty.conf"
write_repo_config "$KITTY_DOTFILES_DIR/current-theme.conf" "$KITTY_DIR/current-theme.conf"
write_repo_config "$KITTY_DOTFILES_DIR/no-preference-theme.auto.conf" "$KITTY_DIR/no-preference-theme.auto.conf"
write_repo_config "$KITTY_DOTFILES_DIR/Tomorrow Night Eighties.conf" "$KITTY_DIR/Tomorrow Night Eighties.conf"

# Recargar configuración en vivo en instancias abiertas de Kitty
pkill -USR1 -u "$REAL_USER" kitty 2>/dev/null || true

# 4. Integración con KDE Plasma 6 y Dolphin
echo "📁 [4/4] Configurando integración con KDE Plasma 6 y Dolphin..."

# Terminal predeterminada en KDE
if command -v kwriteconfig6 &>/dev/null; then
    run_as_user kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "kitty" 2>/dev/null || true
    run_as_user kwriteconfig6 --file kdeglobals --group General --key TerminalService "kitty.desktop" 2>/dev/null || true

    # Atajo global Ctrl+Alt+T en KDE
    run_as_user kwriteconfig6 --file kglobalshortcutsrc --group "services" --group "kitty.desktop" --key "_launch" "Ctrl+Alt+T,none,Kitty Terminal" 2>/dev/null || true
fi

# Acción de menú contextual en Dolphin (KIO Servicemenus)
SERVICEMENUS_DIR="$USER_HOME/.local/share/kio/servicemenus"
run_as_user mkdir -p "$SERVICEMENUS_DIR"
cat <<'EOF' | run_as_user tee "$SERVICEMENUS_DIR/open-in-kitty.desktop" > /dev/null
[Desktop Entry]
Type=Service
ServiceTypes=KonqPopupMenu/Plugin
MimeType=inode/directory;
Actions=openInKitty;
X-KDE-Priority=TopLevel

[Desktop Action openInKitty]
Name=Abrir en Kitty
Name[es]=Abrir en Kitty
Name[en]=Open in Kitty
Icon=kitty
Exec=kitty --directory "%f"
EOF
run_as_user chmod +x "$SERVICEMENUS_DIR/open-in-kitty.desktop" 2>/dev/null || true

echo "==========================================================="
echo "✅ Kitty se ha configurado exitosamente para KDE Plasma 6."
echo "   • Tema Tomorrow Night Eighties con opacidad 75% y blur 50."
echo "   • Fuente: JetBrainsMono Nerd Font Mono (ligaduras activas)."
echo "   • Atajo global: Ctrl+Alt+T asignado en KDE."
echo "   • Menú Dolphin: 'Abrir en Kitty' disponible en clic derecho."
echo "==========================================================="
