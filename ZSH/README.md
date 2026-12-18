# Configuración ZSH

Configuración modular de Zsh para Linux (Debian / KDE Plasma / Wayland), basada en Oh My Zsh y Powerlevel10k.

## Estructura

```text
.
├── .zshrc                  # Punto de entrada principal
├── .p10k.zsh               # Configuración del prompt Powerlevel10k
├── .zsh_aliases            # Alias personales
└── .zshrc.d/               # Módulos cargados automáticamente
    ├── aliases.sh          # Alias de listado (eza/lsd/ls) y utilidades
    ├── environment.sh      # Variables de entorno, PATH y runtimes
    ├── functions.sh        # Funciones de shell (archivos, sistema, multimedia)
    ├── history.sh          # Configuración del historial
    ├── java.zsh            # Entorno Java/OpenJDK y Maven
    ├── nodejs.zsh          # Ajustes de Node.js/Corepack
    ├── options.sh          # Opciones de navegación y completado
    └── podman-functions.sh # Utilidades para Podman y Quadlets
```

## Requisitos

- [Zsh](https://www.zsh.org/)
- [Oh My Zsh](https://ohmyz.sh/)
- [Powerlevel10k](https://github.com/romkatv/powerlevel10k) en `~/.oh-my-zsh/custom/themes/powerlevel10k`
- Plugins de Oh My Zsh:
  - `git` (incluido en OMZ)
  - [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
  - [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)

### Opcionales

- `fzf` — búsqueda difusa (historial, archivos y directorios)
- `zoxide` — navegación rápida entre directorios
- `eza` o `lsd` — listado de archivos mejorado (con fallback a `ls`)
- `fastfetch` — información del sistema
- `nvim` — editor por defecto (fallback a `nano`)
- `podman` — contenedores rootless y utilidades Quadlets
- `nvm`, `cargo`, `go`, `java` — runtimes detectados automáticamente si están instalados

## Instalación

1. Copiar los archivos en el directorio home:

   ```sh
   cp -a .zshrc .zsh_aliases .p10k.zsh .zshrc.d ~/
   ```

2. Iniciar una nueva sesión de Zsh:

   ```sh
   exec zsh
   ```

## Características

- **Prompt**: Powerlevel10k con instant prompt.
- **Completado**: integración con el sistema de completado de Oh My Zsh y `fpath` de usuario.
- **Historial**: historial amplio, compartido entre sesiones y sin duplicados.
- **Navegación**: atajos de teclado estándar, `AUTO_CD`, corrección tipográfica y globbing extendido.
- **Búsqueda**: integración con `fzf` (`Ctrl+R`, `Ctrl+T`, `Alt+C`) y `zoxide`.
- **Entorno**: configuración de PATH, locale, editor y toolchains con guardas anti-duplicado.
- **Escritorio**: ajustes para Wayland, KDE Plasma, Qt, Electron y Firefox.
- **Contenedores**: integración con Podman (socket rootless) y funciones para Quadlets/systemd.
- **Modularidad**: todos los archivos `~/.zshrc.d/*.{sh,zsh}` se cargan automáticamente.

## Personalización

- Prompt: ejecutar `p10k configure` o editar `~/.p10k.zsh`.
- Alias personales: editar `~/.zsh_aliases`.
- Variables y PATH: editar `~/.zshrc.d/environment.sh`.
- Funciones y alias adicionales: agregar scripts en `~/.zshrc.d/`.
