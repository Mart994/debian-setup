# =============================================================================
# ARCHIVO DE ALIASES (aliases.sh)
# =============================================================================
# Atajos de listado de archivos (eza / lsd / ls). Compatible con Bash y Zsh.
# Añade aquí tus propios aliases.

# Evitar ejecución en subshells y sesiones no interactivas
[[ $- != *i* ]] && return 0 2>/dev/null || true

# -----------------------------------------------------------------------------
# 1. LISTADO DE ARCHIVOS (MODERNO CON FALLBACK)
# -----------------------------------------------------------------------------
if command -v eza &> /dev/null; then
    alias ls='eza --icons --git --group-directories-first'
    alias ll='eza -l --icons --git --group-directories-first'
    alias la='eza -la --icons --git --group-directories-first'
    alias lt='eza -l --sort=modified --icons --git --group-directories-first'
    alias tree='eza --tree --icons'
elif command -v lsd &> /dev/null; then
    alias ls='lsd --group-directories-first'
    alias ll='lsd -l --group-directories-first'
    alias la='lsd -la --group-directories-first'
    alias tree='lsd --tree'
else
    alias ls='ls --color=auto --group-directories-first'
    alias ll='ls -lh --color=auto --group-directories-first'
    alias la='ls -lAh --color=auto --group-directories-first'
fi

# -----------------------------------------------------------------------------
# 2. FASTFETCH
# -----------------------------------------------------------------------------
if command -v fastfetch &> /dev/null; then
    alias ff='fastfetch'
fi
