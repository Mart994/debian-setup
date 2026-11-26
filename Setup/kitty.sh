#!/usr/bin/env bash
# ==============================================================================
# kitty.sh - Instalación y Configuración de Kitty Terminal para Debian 13
# Entorno: KDE Plasma 6 (Wayland)
# ==============================================================================
# Características configuradas:
# - Tema de colores propio en ~/.config/kitty/current-theme.conf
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
  (sin argumentos)      Instala Kitty vía APT, genera la configuración (kitty.conf + tema)
                        y configura la integración con KDE Plasma 6 (atajo Ctrl+Alt+T y Dolphin).
  --config-only         Aplica la configuración de Kitty e integración KDE sin ejecutar APT.
  --status, -s          Muestra el estado de instalación de Kitty, fuentes e integración en KDE.
  --help, -h            Muestra este mensaje de ayuda.

Características aplicadas:
  • Tema:             Colores propios (current-theme.conf, fondo #1e1c44).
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

# 3. Generar kitty.conf y el tema de colores
echo "🎨 [3/4] Generando configuración de Kitty..."
write_config "$KITTY_DIR/kitty.conf" <<'EOF'
# =============================================================================
# KITTY - DEBIAN 13 TRIXIE (KDE PLASMA 6 WAYLAND)
# Colores en current-theme.conf (incluido al final)
# =============================================================================

# --- Fuente (JetBrainsMono Nerd Font Mono, con ligaduras) ---
font_family      family="JetBrainsMono Nerd Font Mono"
bold_font        auto
italic_font      auto
bold_italic_font auto
disable_ligatures never

# --- Transparencia y desenfoque (Wayland / KWin) ---
background_opacity   0.75
background_blur      50
linux_display_server auto

# --- Ventana ---
hide_window_decorations no
confirm_os_window_close 0
remember_window_size    no
initial_window_width    120c
initial_window_height   32c

# --- Cursor ---
cursor_trail 1

# --- Pestañas ---
tab_bar_edge  top
tab_bar_style fade

# --- Portapapeles y ratón ---
copy_on_select no
map ctrl+shift+c copy_to_clipboard
map ctrl+shift+v paste_from_clipboard
mouse_map right press ungrabbed paste_from_clipboard

# --- Historial (scrollback) ---
scrollback_lines              10000
scrollback_pager_history_size 20

# --- Integración con la shell (bash/zsh; es el valor por defecto de Kitty) ---
# Saltar entre prompts, ver la salida del último comando y abrir pestañas en
# la misma carpeta.
shell_integration enabled

# --- Campana ---
enable_audio_bell yes
linux_bell_theme  __custom

# --- Pestañas: atajos ---
map ctrl+shift+t     new_tab_with_cwd
map ctrl+shift+q     close_tab
map ctrl+shift+right next_tab
map ctrl+shift+left  previous_tab
map alt+1 goto_tab 1
map alt+2 goto_tab 2
map alt+3 goto_tab 3
map alt+4 goto_tab 4
map alt+5 goto_tab 5

# --- Tamaño de letra ---
map ctrl+equal       change_font_size all +1.0
map ctrl+plus        change_font_size all +1.0
map ctrl+kp_add      change_font_size all +1.0
map ctrl+minus       change_font_size all -1.0
map ctrl+kp_subtract change_font_size all -1.0
map ctrl+0           change_font_size all 0

# --- Recargar configuración en vivo ---
map ctrl+shift+f5 load_config_file

# --- Tema de colores ---
include current-theme.conf
EOF

write_config "$KITTY_DIR/current-theme.conf" <<'EOF'
background            #1e1c44
foreground            #f8dbc0
cursor                #eebf37
selection_background  #6f6a4e
color0                #050404
color8                #4e7bbf
color1                #bc0013
color9                #fc5e59
color2                #49b117
color10               #9dff6e
color3                #e6741d
color11               #efc11a
color4                #0f49c6
color12               #1896c6
color5                #665992
color13               #9a5952
color6                #6fa497
color14               #c8f9f3
color7                #f8dbc0
color15               #f5f4fb
selection_foreground #1e1c44

# START_AUTOGENERATED_TAB_STYLE
# Feel free to update these colors manually and remove these comments.
active_tab_foreground   #eeeeee
active_tab_background   #6f6a4e
inactive_tab_foreground #f8dbc0
inactive_tab_background #181636
# END_AUTOGENERATED_TAB_STYLE
EOF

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
echo "   • Tema propio con opacidad 75% y blur 50."
echo "   • Fuente: JetBrainsMono Nerd Font Mono (ligaduras activas)."
echo "   • Atajo global: Ctrl+Alt+T asignado en KDE."
echo "   • Menú Dolphin: 'Abrir en Kitty' disponible en clic derecho."
echo "==========================================================="
