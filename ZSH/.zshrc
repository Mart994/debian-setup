# =============================================================================
# ZSH CONFIGURATION (.zshrc) - Oh My Zsh + Powerlevel10k
# Punto intermedio: configuración personal + configuración de internet
# Debian 13 / KDE Plasma / Wayland
# =============================================================================

# Powerlevel10k instant prompt (debe estar cerca del inicio).
# El código que pueda pedir input (contraseñas, confirmaciones) va arriba de este bloque.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# -----------------------------------------------------------------------------
# 1. OPCIONES BÁSICAS Y ATAJOS DE TECLADO (de .zshrc_nuevo)
# -----------------------------------------------------------------------------
unsetopt BEEP

bindkey -e
bindkey '^[[H'   beginning-of-line    # Home
bindkey '^[[F'   end-of-line          # End
bindkey '^[[1~'  beginning-of-line    # Home (alternativo)
bindkey '^[[4~'  end-of-line          # End (alternativo)
bindkey '^[[3~'  delete-char          # Supr
bindkey '^[[2~'  overwrite-mode       # Insert
bindkey '^[[1;5C' forward-word        # Ctrl+ flecha derecha
bindkey '^[[1;5D' backward-word       # Ctrl+ flecha izquierda

# Rutas de autocompletado adicionales (antes de que OMZ ejecute compinit).
fpath=("$HOME/.local/share/zsh/site-functions" "$HOME/.zfunc" $fpath)

# -----------------------------------------------------------------------------
# 2. OH MY ZSH + POWERLEVEL10K (base personal)
# -----------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

zstyle ':omz:update' mode auto
HIST_STAMPS="dd/mm/yyyy"

# zsh-syntax-highlighting DEBE ser el último plugin.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

# Autosuggestions (configuración antes de cargar el plugin de OMZ).
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#555555'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_USE_ASYNC=1

source "$ZSH/oh-my-zsh.sh"

# Syntax highlighting (los estilos se aplican en tiempo de renderizado).
ZSH_HIGHLIGHT_STYLES[command]='fg=#ff7d2e'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#ff7d2e'
ZSH_HIGHLIGHT_STYLES[function]='fg=#ff7d2e'
ZSH_HIGHLIGHT_STYLES[keyword]='fg=#ef5a33'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#fec431'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#fec431'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#555555'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ee5a6f'

# -----------------------------------------------------------------------------
# 3. ALIASES Y PROMPT
# -----------------------------------------------------------------------------
[[ -f "$HOME/.zsh_aliases" ]] && source "$HOME/.zsh_aliases"
[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"

# -----------------------------------------------------------------------------
# 4. HERRAMIENTAS INTERACTIVAS
# -----------------------------------------------------------------------------
# Zoxide (cd inteligente).
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# FZF (Ctrl+R, Ctrl+T, Alt+C y completado) con fallback a los archivos del sistema.
if command -v fzf &>/dev/null; then
    if ! eval "$(fzf --zsh 2>/dev/null)"; then
        [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh
        [[ -f /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
    fi
fi

# Fix SSH para Kitty.
[[ "$TERM" == "xterm-kitty" ]] && alias ssh='TERM=xterm-256color ssh'

# Zed con GPU emulada.
export ZED_ALLOW_EMULATED_GPU=1

# -----------------------------------------------------------------------------
# 5. CONFIGURACIÓN MODULAR (~/.zshrc.d)
#    PATH, NVM, Cargo, Wayland/Qt, Podman, Java, Python, Node, historial,
#    opciones, aliases y funciones se cargan desde ahí (ver environment.sh).
# -----------------------------------------------------------------------------
if [[ -d "$HOME/.zshrc.d" ]]; then
    for script in "$HOME/.zshrc.d"/*.{sh,zsh}(N); do
        [[ -r "$script" ]] && source "$script"
    done
    unset script
fi
