# ----------------- home.nix ----------------- #
{ config, pkgs, inputs,  ... }:

let
  # Zen con el ffmpeg del sistema: su decodificador propio no soporta AAC,
  # y sin AAC los videos de Instagram/Facebook suenan en silencio.
  zen = pkgs.symlinkJoin {
    name = "zen-browser-ffmpeg";
    paths = [ inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/zen --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath [ pkgs.ffmpeg ]}
    '';
  };
in
{
  imports = [ ./theme.nix ]; # colores y fuente de todo el sistema

  home.username = "falo";
  home.homeDirectory = "/home/falo";

  home.sessionVariables = {
    TERMINAL = "kitty";

    NIXOS_OZONE_WL = "1"; # Fuerza a apps de Electron (como ZapZap) a usar Wayland
    GTK_USE_PORTAL = 1;
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "Hyprland";
    
    DEFAULT_BROWSER = "${zen}/bin/zen";
  };

# PROGRAMAS
  home.packages = with pkgs; [
# bare minimum
    tree
    pstree
    kitty
    fastfetch
    libnotify   # notify-send
    quickshell  # panel lateral (wifi + notificaciones)
    btop
    zen # zen-browser con ffmpeg (ver arriba)
#multimedia
    bluetui
    pavucontrol playerctl pamixer
    imv gimp
    grim slurp 
    easyeffects
    (mpv.override { scripts = [ mpvScripts.mpris ]; }) # mpris: playerctl/waybar lo controlan
    drawing
	pinta
#portapapeles
    wl-clipboard 
    cliphist
#thunar 
    thunar
    thunar-volman
    thunar-archive-plugin
# dev 
    (pkgs.lib.hiPrio gcc)
    gnumake
    glib
    cmake
    clang
	clang-tools
    rustc          # Añadido para compilar con rust
    cargo          # Gestor de paquetes/entorno de Rust
    (python3.withPackages (ps: with ps; [
      matplotlib
      numpy
      fastapi
      uvicorn
      python-multipart
      httpx
      scikit-learn
      # Puedes agregar más aquí, como pandas o scikit-learn
    ]))
    pyright
    nodejs
    pnpm
    intelephense
    typescript-language-server # (ts_ls)
    vscode-langservers-extracted # (eslint)
    ripgrep     #para nvim telescope
    fd          #para nvim telescope
    fzf         #para nvim fzf-lua (picker)
	jdk21   #JDK para java
    maven 
    graphviz-nox  # dots para compi
    jq
    watchman
    android-studio
#code
    vscode-fhs
    antigravity-ide
    #postman
    #jetbrains.idea
    #jetbrains.webstorm
    jetbrains.clion
    codex
    claude-code
# utilidades
    unzip
    zip
    testdisk
    calc 
    wifitui
    gitu
    lsd
    gdb
    ripdrag     # drag and drop desde terminal (usado por yazi)
	valgrind
	markitdown
	yt-dlp
#apps
    localsend
    zoom-us
    discord
    obsidian
    zapzap
    onlyoffice-desktopeditors
    davinci-resolve
    obs-studio
    google-chrome
    sioyek
#terriblemente estetica
    bibata-cursors
    cava
#juego
    armagetronad
    mangohud          # Overlay de FPS, frametime, GPU/CPU usage
    prismlauncher
#testeo

# 
	godot
  ];

## ----------------- TERMINAL -----------------------------
# STARSHIP
  programs.starship = {
    enable = true;
    enableZshIntegration = true; # <-- Añade esto para que se muestre en Zsh
    settings = {
    add_newline = false;
    };
  };
  # ZSH
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
      strategy = [ "history" "completion" ];
    };
    syntaxHighlighting.enable = true;
    history = {
      size = 50000;
      save = 50000;
      ignoreAllDups = true; # sin repetidos, para que las sugerencias sean mas utiles
      ignoreSpace = true;   # comandos que empiezan con espacio no se guardan
      share = true;         # historial compartido entre terminales abiertas
    };
    plugins = [{
      name = "fzf-tab";
      src = pkgs.zsh-fzf-tab;
      file = "share/fzf-tab/fzf-tab.plugin.zsh";
    }];
    zsh-abbr = {
      enable = true;
      abbreviations = {
        gc   = ''git commit -m "%"'';
     	gs = "git status";
    	gd = "git diff HEAD .";
		nixwasa = "sudo nixos-rebuild switch --flake /home/falo/.config/nix";
    	carajoquieroespacio = "sudo nix-env -p /nix/var/nix/profiles/system --delete-generations old && nix-env --delete-generations old && sudo nix-collect-garbage -d && nix-store --optimize";
		fmem = "fastfetch | grep 'Memory'  && fastfetch | grep 'Swap' && fastfetch | grep 'Disk'";
    	files = "cat /home/falo/.config/nix/configuration.nix /home/falo/.config/nix/home.nix | wl-copy";
    	lsd = "lsd --tree --depth=1";
      };
    };
    sessionVariables.ABBR_SET_EXPANSION_CURSOR = 1;
    initContent = ''
      cppa() {
        if [ -z "$1" ]; then
          echo "Error: Falta el archivo. q vas a compilar ps xdd"
          return 1
        fi

        local nombre="''${1%.cpp}"
        mkdir -p output
        g++ "$1" -o "output/$nombre.out" && "./output/$nombre.out"
      }
      bindkey '^[^?' backward-kill-word

      autoload -Uz select-word-style
      select-word-style shell

      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word

      # completions sin importar mayusculas, y con previews en el menu de fzf-tab
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':completion:*:descriptions' format '[%d]'
      zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
      zstyle ':fzf-tab:*' switch-group '<' '>'
    '';
  };
  # Ctrl+R: buscar en el historial con fzf | Ctrl+T: insertar archivo | Alt+C: cd a carpeta
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.bash.enable = true;

# PANEL LATERAL: quickshell (wifi, bluetooth, notificaciones), config en ~/.config/quickshell
#   lo arranca hypr/stuff/auto.lua tras exportar el entorno de wayland;
#   si se cae, systemd lo vuelve a levantar (si no, te quedas sin notificaciones)
  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell: panel lateral (wifi, bluetooth, notificaciones)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.quickshell}/bin/qs";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };

# YAZI
programs.yazi = {
  enable = true;
  shellWrapperName = "y";
  plugins = {
    drag = pkgs.yaziPlugins.drag;
  };
  settings = {
    opener = {
      zen = [
        { run = ''zen "$@"''; block = false; desc = "Zen Browser"; }
      ];
      obsidian = [
        { run = ''obsidian "obsidian://open?path=$1"''; block = false; desc = "Obsidian"; }
      ];
    };
  };
  keymap = {
    mgr.prepend_keymap = [
      {
        on = [ "<C-d>" ];
        run = "plugin drag";
        desc = "Drag and drop";
      }
    ];
  };
};
## -----------------          -----------------------------

# -------------------------------- NEOVIM
programs.neovim = {
  enable = true;
  defaultEditor = true;
  withRuby = false;   
  withPython3 = false;
  plugins = with pkgs.vimPlugins; [
    nvim-treesitter.withAllGrammars
  ];
  initLua = ''
    require("config.lazy")

    vim.cmd([[
      cnoreabbrev W  w
      cnoreabbrev Q  q
      cnoreabbrev Wq wq
      cnoreabbrev WQ wq
      cnoreabbrev Qa qa
    ]])
  '';
};
# ----------para davinci-resolve y que se guarden en una carpeta especifica
  xdg.userDirs = {
    enable = true;
    setSessionVariables = true;
    createDirectories = false;    #para que no me cree las putas carpetas tipo windows en el ~/ 

    # Redirigimos TODO a tu carpeta centralizada
    desktop = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Desktop";
    documents = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Documents";
    download = "${config.home.homeDirectory}/downloads";
    music = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Music";
    pictures = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Pictures";
    publicShare = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Public";
    templates = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Templates";
    videos = "${config.home.homeDirectory}/cosasquenoquieroqueocupensupropiacarpeta/Videos";
  };

#-----------------------
home.pointerCursor = {
    enable = true; 
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
  };

gtk.gtk4.theme = config.gtk.theme;

dconf.settings = {
    "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
    };
};


gtk = {
    enable = true;
    theme = {
        package = pkgs.colloid-gtk-theme.override {
          themeVariants = [ "purple" ];
          colorVariants = [ "dark" ];
          tweaks = [ "black" ];
        };
        name = "Colloid-Purple-Dark"; # el nombre cambia segun themeVariants
    };
    iconTheme = {
        package = pkgs.papirus-icon-theme;
        name = "Papirus-Dark";
    };
};
#-----------------------
# Configuración de aplicaciones por defecto
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/jpeg" = [ "imv.desktop" ];
      "image/png" = [ "imv.desktop" ];
      "image/gif" = [ "imv.desktop" ];
      "image/webp" = [ "imv.desktop" ];
      "image/bmp" = [ "imv.desktop" ];
      "image/tiff" = [ "imv.desktop" ];
      "image/svg+xml" = [ "imv.desktop" ];
      "video/mp4" = [ "mpv.desktop" ];
      "video/quicktime" = [ "mpv.desktop" ]; # para archivos .mov
      "video/x-matroska" = [ "mpv.desktop" ]; # para archivos .mkv
      "video/webm" = [ "mpv.desktop" ];
      "audio/mpeg" = [ "mpv.desktop" ]; # .mp3
      "audio/flac" = [ "mpv.desktop" ];
      "audio/ogg" = [ "mpv.desktop" ];
      "audio/opus" = [ "mpv.desktop" ];
      "audio/wav" = [ "mpv.desktop" ];
      "audio/x-wav" = [ "mpv.desktop" ];
      "audio/mp4" = [ "mpv.desktop" ]; # .m4a
      "audio/aac" = [ "mpv.desktop" ];
      "text/txt" = [ "nvim.desktop" ];
      "text/html" = [ "zen.desktop" ];
      "application/pdf" = [ "zen.desktop" ];
      "x-scheme-handler/http" = [ "zen.desktop" ];
      "x-scheme-handler/https" = [ "zen.desktop" ];
      "x-scheme-handler/about" = [ "zen.desktop" ];
    };
  };
#-------------------- NEOVIM DESKTOP OVERRIDE
  xdg.desktopEntries.nvim = {
    name = "Neovim";
    genericName = "Text Editor";
    exec = "kitty -e nvim %F"; 
    terminal = false; 
    categories = [ "Utility" "TextEditor" ];
    mimeType = [ "text/plain" "text/txt" ];
  };
#BRILLO
  services.swayosd.enable = true;

# INACTIVIDAD: atenua -> bloquea -> apaga pantalla -> suspende
#   videos/juegos que pidan idle-inhibit (mpv, zen con video) lo pausan solos
#   dpms va en sintaxis lua porque hyprctl dispatch ahora evalua hl.dispatch(...)
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session"; # bloquea antes de suspender
        after_sleep_cmd = ''hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' '';
      };
      listener = [
        { # 2.5 min: baja el brillo
          timeout = 150;
          on-timeout = "brightnessctl -s set 10%";
          on-resume = "brightnessctl -r";
        }
        { # 5 min: bloquea
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        { # 5.5 min: apaga la pantalla
          timeout = 330;
          on-timeout = ''hyprctl dispatch 'hl.dsp.dpms({ action = "off" })' '';
          on-resume = ''hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' && brightnessctl -r'';
        }
        { # 15 min: suspende
          timeout = 900;
          on-timeout = "systemctl suspend";
        }
      ];
    };
  };




#-----------------------
  home.stateVersion = "25.11"; 
  programs.home-manager.enable = true;
}





