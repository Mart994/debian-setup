#!/usr/bin/env bash
# ==============================================================================
# zsh-setup.sh - Instalación y Configuración del Entorno Zsh en Golden Dog Linux
# Sistema: Golden Dog Linux (Debian 13 Trixie) | Escritorio: KDE Plasma (Wayland)
# ==============================================================================
# Características:
#   - Instalación de Zsh y Git vía APT.
#   - Instalación de Oh My Zsh, Powerlevel10k, zsh-autosuggestions y
#     zsh-syntax-highlighting desde GitHub en ~/.oh-my-zsh.
#   - Despliegue de los dot files canónicos de ZSH/ (.zshrc, .zsh_aliases, .p10k.zsh).
#   - Carga modular en ~/.zshrc.d/ desde Bash.Setup/*.sh y módulos .zsh.
#   - Opciones CLI: --status / -s, --default-shell / -d, --help / -h.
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

REAL_UID=$(id -u "$REAL_USER" 2>/dev/null || echo "1000")

if [ "$EUID" -ne 0 ]; then
    if ! command -v sudo &> /dev/null; then
        echo "❌ Error: 'sudo' no está disponible."
        exit 1
    fi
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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BASH_SETUP_DIR="$WORKSPACE_ROOT/Bash.Setup"
ZSH_DOTFILES_DIR="$WORKSPACE_ROOT/ZSH"

ZSHRC="$USER_HOME/.zshrc"
ZSHRC_D="$USER_HOME/.zshrc.d"
ZSH_ALIASES="$USER_HOME/.zsh_aliases"
P10K_CONFIG="$USER_HOME/.p10k.zsh"
OMZ_DIR="$USER_HOME/.oh-my-zsh"
OMZ_CUSTOM="$OMZ_DIR/custom"

# ------------------------------------------------------------------------------
# 2. AYUDA Y ESTADO
# ------------------------------------------------------------------------------
show_help() {
    cat <<EOF
🐚 Configurador del Entorno Zsh - Golden Dog Linux (Debian 13 KDE Plasma)

Uso:
  $0 [OPCIÓN]

Opciones:
  (sin argumentos)       Instala Zsh, Git, Oh My Zsh, Powerlevel10k y plugins desde
                         GitHub; despliega ~/.zshrc, ~/.zsh_aliases y ~/.p10k.zsh y
                         configura ~/.zshrc.d/.
  --status, -s           Muestra el diagnóstico de Zsh, OMZ, plugins y dot files.
  --default-shell, -d    Configura Zsh como el intérprete de comandos predeterminado del usuario.
  --help, -h             Muestra este mensaje de ayuda.

Características configuradas:
  • Prompt:              Powerlevel10k con instant prompt (configuración en ~/.p10k.zsh).
  • Plugins OMZ:         git, zsh-autosuggestions y zsh-syntax-highlighting.
  • Búsqueda y Naveg:    FZF (Ctrl+R / Ctrl+T / Alt+C) y Zoxide (comando 'z').
  • Arquitectura:        Carga modular en ~/.zshrc.d/ vinculada a Bash.Setup/.
  • Runtimes:            Integración con nvm, Cargo, Podman, Java, Python y Node.js.
EOF
}

show_status() {
    echo "================================================================="
    echo "🔍 ESTADO DEL ENTORNO ZSH - GOLDEN DOG LINUX (DEBIAN 13)"
    echo "================================================================="
    local cur_shell
    cur_shell=$(getent passwd "$REAL_USER" | cut -d: -f7 2>/dev/null || echo "$SHELL")
    echo "• Usuario:                      $REAL_USER (UID $REAL_UID)"
    echo "• Shell predeterminada:         $cur_shell $([ "$cur_shell" = "$(command -v zsh 2>/dev/null)" ] && echo "✅ (Zsh)" || echo "ℹ️ (No es Zsh)")"
    echo "-----------------------------------------------------------------"
    echo "📦 Paquetes oficiales APT:"
    for pkg in zsh git; do
        if dpkg -s "$pkg" &>/dev/null; then
            local ver
            ver=$(dpkg -s "$pkg" 2>/dev/null | grep -i "^Version:" | awk '{print $2}' || echo "instalado")
            printf "  • %-10s ✅ Instalado (v%s)\n" "$pkg" "$ver"
        else
            printf "  • %-10s ❌ No instalado\n" "$pkg"
        fi
    done
    echo "-----------------------------------------------------------------"
    echo "📄 Archivos de configuración:"
    echo "  • ~/.zshrc:                   $([ -f "$ZSHRC" ] && echo "✅ Presente ($(wc -l < "$ZSHRC") líneas)" || echo "❌ Ausente")"
    echo "  • ~/.zsh_aliases:             $([ -f "$ZSH_ALIASES" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "  • ~/.p10k.zsh:                $([ -f "$P10K_CONFIG" ] && echo "✅ Presente ($(wc -l < "$P10K_CONFIG") líneas)" || echo "❌ Ausente")"
    echo "  • Directorio ~/.zshrc.d/:     $([ -d "$ZSHRC_D" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "  • Dot files del repo:         $([ -d "$ZSH_DOTFILES_DIR" ] && echo "✅ $ZSH_DOTFILES_DIR" || echo "❌ No encontrados ($ZSH_DOTFILES_DIR)")"
    if [ -d "$ZSHRC_D" ]; then
        local count_links count_broken count_zsh
        count_links=$(find "$ZSHRC_D" -maxdepth 1 -type l 2>/dev/null | wc -l)
        count_broken=$(find -L "$ZSHRC_D" -maxdepth 1 -type l 2>/dev/null | wc -l)
        count_zsh=$(find "$ZSHRC_D" -maxdepth 1 -type f -name "*.zsh" 2>/dev/null | wc -l)
        echo "    - Enlaces simbólicos (Bash.Setup): $count_links activos ($count_broken rotos)"
        echo "    - Módulos específicos (.zsh):      $count_zsh archivos"
    fi
    echo "-----------------------------------------------------------------"
    echo "🔌 Oh My Zsh y plugins:"
    echo "  • Oh My Zsh:                  $([ -f "$OMZ_DIR/oh-my-zsh.sh" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "  • Powerlevel10k:              $([ -f "$OMZ_CUSTOM/themes/powerlevel10k/powerlevel10k.zsh-theme" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "  • zsh-autosuggestions:        $([ -f "$OMZ_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "  • zsh-syntax-highlighting:    $([ -f "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && echo "✅ Presente" || echo "❌ Ausente")"
    echo "================================================================="
}

# ------------------------------------------------------------------------------
# 3. CAMBIAR SHELL PREDETERMINADA
# ------------------------------------------------------------------------------
set_default_shell() {
    local zsh_bin
    zsh_bin=$(command -v zsh 2>/dev/null || echo "/usr/bin/zsh")

    if [ ! -x "$zsh_bin" ]; then
        echo "❌ Error: Zsh no está instalado en el sistema. Ejecuta primero la instalación."
        exit 1
    fi

    local current_shell
    current_shell=$(getent passwd "$REAL_USER" | cut -d: -f7 2>/dev/null || echo "$SHELL")

    if [ "$current_shell" = "$zsh_bin" ]; then
        echo "✅ Zsh ya es el shell predeterminado para el usuario '$REAL_USER'."
        return 0
    fi

    echo "⚙️ Configurando '$zsh_bin' como shell predeterminado para '$REAL_USER'..."
    if ! grep -Fxq "$zsh_bin" /etc/shells; then
        echo "$zsh_bin" | $SUDO tee -a /etc/shells > /dev/null
    fi

    $SUDO chsh -s "$zsh_bin" "$REAL_USER"
    echo "✅ Shell predeterminado actualizado a Zsh. Se aplicará en el próximo inicio de sesión."
}

# ------------------------------------------------------------------------------
# 4. DESPLIEGUE
# ------------------------------------------------------------------------------
backup_if_changed() {
    local src="$1" dest="$2" stamp
    stamp=$(date +%Y%m%d_%H%M%S)
    if [ -f "$dest" ] && ! cmp -s "$src" "$dest"; then
        run_as_user cp "$dest" "$dest.bak.$stamp"
        echo "   💾 Respaldo: $dest.bak.$stamp"
    fi
    run_as_user cp "$src" "$dest"
    echo "   ✅ Escrito: $dest"
}

clone_repo() {
    local url="$1" dest="$2" label="$3"
    if [ -f "$dest/.git" ] || [ -d "$dest/.git" ]; then
        echo "   ✅ $label ya está instalado en $dest"
        return 0
    fi
    if [ -e "$dest" ] && [ "$(ls -A "$dest" 2>/dev/null)" ]; then
        echo "   ⚠️ $dest existe y no es un repositorio Git; se omite $label."
        return 0
    fi
    echo "   ⬇️ Clonando $label en $dest..."
    run_as_user git clone --depth=1 "$url" "$dest"
}

deploy_zsh() {
    echo "================================================================="
    echo "🐚 CONFIGURANDO ENTORNO ZSH - GOLDEN DOG LINUX (DEBIAN 13)"
    echo "================================================================="

    if [ ! -d "$ZSH_DOTFILES_DIR" ]; then
        echo "❌ Error: no se encontraron los dot files en $ZSH_DOTFILES_DIR"
        exit 1
    fi

    echo "ℹ️ [1/5] Instalando paquetes base..."
    local pkg to_install=()
    for pkg in zsh git; do
        if ! dpkg -s "$pkg" &>/dev/null; then
            to_install+=("$pkg")
        fi
    done
    if [ ${#to_install[@]} -gt 0 ]; then
        $SUDO apt-get update -qq
        $SUDO apt-get install -y "${to_install[*]}"
    else
        echo "  ✅ zsh y git ya están instalados."
    fi

    echo "ℹ️ [2/5] Instalando Oh My Zsh, Powerlevel10k y plugins desde GitHub..."
    run_as_user mkdir -p "$OMZ_CUSTOM/themes" "$OMZ_CUSTOM/plugins"
    clone_repo "https://github.com/ohmyzsh/ohmyzsh.git" "$OMZ_DIR" "Oh My Zsh"
    clone_repo "https://github.com/romkatv/powerlevel10k.git" "$OMZ_CUSTOM/themes/powerlevel10k" "Powerlevel10k"
    clone_repo "https://github.com/zsh-users/zsh-autosuggestions.git" "$OMZ_CUSTOM/plugins/zsh-autosuggestions" "zsh-autosuggestions"
    clone_repo "https://github.com/zsh-users/zsh-syntax-highlighting.git" "$OMZ_CUSTOM/plugins/zsh-syntax-highlighting" "zsh-syntax-highlighting"

    echo "ℹ️ [3/5] Desplegando dot files..."
    backup_if_changed "$ZSH_DOTFILES_DIR/.zshrc" "$ZSHRC"
    backup_if_changed "$ZSH_DOTFILES_DIR/.zsh_aliases" "$ZSH_ALIASES"
    backup_if_changed "$ZSH_DOTFILES_DIR/.p10k.zsh" "$P10K_CONFIG"
    run_as_user mkdir -p "$USER_HOME/.cache/zsh" \
        "$USER_HOME/.local/share/zsh/site-functions" "$USER_HOME/.zfunc"

    echo "ℹ️ [4/5] Configurando directorio modular ~/.zshrc.d/..."
    run_as_user mkdir -p "$ZSHRC_D"
    run_as_user find -L "$ZSHRC_D" -maxdepth 1 -type l -exec rm -f {} + 2>/dev/null || true

    if [ -d "$BASH_SETUP_DIR" ]; then
        local sh_file base_name
        for sh_file in "$BASH_SETUP_DIR"/*.sh; do
            [ -f "$sh_file" ] || continue
            base_name="$(basename "$sh_file")"
            run_as_user ln -sfn "$sh_file" "$ZSHRC_D/$base_name"
        done
        echo "  ✅ Scripts de Bash.Setup enlazados en ~/.zshrc.d/."
    fi

    echo "ℹ️ [5/5] Creando módulos específicos (.zsh)..."
    local deb_arch
    deb_arch=$(dpkg --print-architecture 2>/dev/null || echo "amd64")
    run_as_user tee "$ZSHRC_D/java.zsh" > /dev/null <<EOF
# OpenJDK Environment & Optimizations
if [ -d "/usr/lib/jvm/java-21-openjdk-${deb_arch}" ]; then
    export JAVA_HOME="/usr/lib/jvm/java-21-openjdk-${deb_arch}"
elif [ -d "/usr/lib/jvm/default-java" ]; then
    export JAVA_HOME="/usr/lib/jvm/default-java"
fi

if [ -n "\${JAVA_HOME:-}" ] && [ -d "\${JAVA_HOME}/bin" ]; then
    [[ ":\$PATH:" != *":\${JAVA_HOME}/bin:"* ]] && export PATH="\${JAVA_HOME}/bin:\$PATH"
fi

export _JAVA_AWT_WM_NONREPARENTING=1
export _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true"
export MAVEN_ARGS="-T 1C"
export MAVEN_OPTS="-Xms512m -Xmx4096m -XX:+UseG1GC"
EOF

    run_as_user tee "$ZSHRC_D/nodejs.zsh" > /dev/null <<'EOF'
# Node.js & Corepack Environment Settings
export COREPACK_ENABLE_DOWNLOAD_PROMPT=0
_CPU_JOBS=$(nproc 2>/dev/null || echo 4)
export JOBS="$_CPU_JOBS"
export npm_config_jobs="$_CPU_JOBS"
unset _CPU_JOBS
EOF

    run_as_user rm -f "$ZSHRC_D/mise.zsh"

    echo ""
    show_status
    echo "================================================================="
    echo "✅ Entorno Zsh configurado con éxito en Golden Dog Linux (Debian 13)."
    echo "💡 Para probarlo de inmediato, ejecuta:  exec zsh"
    echo "💡 Para fijarlo como shell por defecto:  $0 --default-shell"
    echo "================================================================="
}

# ------------------------------------------------------------------------------
# 5. ENTRADA PRINCIPAL
# ------------------------------------------------------------------------------
case "${1:-}" in
    --status|-s|status)
        show_status
        exit 0
        ;;
    --default-shell|-d)
        set_default_shell
        exit 0
        ;;
    --help|-h|help)
        show_help
        exit 0
        ;;
    "")
        deploy_zsh
        ;;
    *)
        echo "❌ Opción no reconocida: $1"
        show_help
        exit 1
        ;;
esac
