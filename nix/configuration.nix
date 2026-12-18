# ----------------- configuration.nix ----------------- #
{ config, lib, pkgs, inputs, ... }:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  imports =
    [ ./hardware-configuration.nix ];
#flakes
nix.settings.experimental-features = [ "nix-command" "flakes" ];

# Garbage collection automático
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };



  boot.loader = {
    efi = {
      canTouchEfiVariables = true; 
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;

      useOSProber =             false;
      efiInstallAsRemovable =   false;
      copyKernels =             false;

      gfxmodeEfi = "1920x1080";
      # sin esto, al elegir una entrada se ve el fondo gris "NixOS" mientras carga el kernel
      splashImage = null;

      theme = pkgs.stdenv.mkDerivation {
        pname = "lobocorp-grub-theme";
        version = "0-unstable-4c5b99e";

        src = pkgs.fetchFromGitHub {
          owner = "rats-scamper";
          repo = "LoboGrubTheme";
          rev = "4c5b99e2913ed3d9c534b9cb4b2381ccd0d58ce6"; # commit fijo para que el hash no se rompa
          hash = "sha256-SSMJ/f90rxisDmoF1ueL52urNF2+b4JFgMGgcWnTsdc=";
        };

        installPhase = ''
          mkdir -p $out
          cp -r lobocorp/* $out/
        '';
    };
    };
    systemd-boot.enable = false; 
  };

# PLYMOUTH: animacion de arranque en vez de texto de consola
  boot.plymouth = {
    enable = true;
    theme = "bgrt"; # fondo negro + logo del fabricante + spinner
  };
  # KMS temprano en la iGPU (la que maneja la pantalla del laptop) para que plymouth tenga pantalla desde el inicio
  boot.initrd.kernelModules = [ "amdgpu" ];
  # arranque silencioso: sin mensajes del kernel encima de la animacion
  boot.consoleLogLevel = 3;
  # boot.initrd.verbose ya no existe (se elimino el stage 1 scripted); con systemd en el initrd lo silencian los rd.* de abajo
  boot.kernelParams = [ "quiet" "splash" "udev.log_level=3" "rd.udev.log_level=3" "rd.systemd.show_status=auto" "vt.global_cursor_default=0" ]; # sin cursor parpadeando en el tty

#---------------------------------------------|
  networking.hostName = "nixos-btw";         #|
  networking.networkmanager.enable = true;   #|
  time.timeZone = "America/Lima";            #|
  i18n.defaultLocale = "es_PE.UTF-8";        #|
  services.xserver.xkb.layout = "latam";     #|
#---------------------------------------------|

# login automático directo a hyprland con greetd (sin pasar por el tty ni mostrar texto)
#   initial_session: al prender entra solo como falo
#   default_session: si cierras hyprland, sale tuigreet para volver a entrar
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "start-hyprland";
        user = "falo";
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd start-hyprland";
        user = "greeter";
      };
    };
  };
  # que los logs de greetd no se impriman encima del tty
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };

## keyring (Secret Service por D-Bus) para apps que guardan credenciales (zapfast, etc.)
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true; # desbloquea el keyring al loguear con tuigreet
  security.pam.services.hyprlock.enableGnomeKeyring = true;
  programs.seahorse.enable = true; # GUI para gestionar el keyring

##     USUARIO
  users.mutableUsers = true;
  users.users.falo = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "bluetooth" "video" "audio" "docker" "input" "libvirtd" ];
  };

##     PROGRAMAS
  programs.git.enable = true;
  programs.firefox.enable = true;
  programs.dconf.enable = true;
  programs.zsh.enable = true;
# hyrprland
  services.hypridle.enable = true;
  programs.hyprland = {
    enable = true;
    package = pkgs.hyprland;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
  };
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config = {
      common.default = [ "gtk" ];
      hyprland = {
        default = [ "gtk" "hyprland" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
      };
    };
  };
# spicetify  
  programs.spicetify = {
    enable = true;
	theme = spicePkgs.themes.text; 
    enabledExtensions = with spicePkgs.extensions; [
			shuffle         #Reemplaza el algoritmo aleatorio de Spotify por uno realmente aleatorio
			hidePodcasts
			adblock
    ];
    enabledCustomApps = with spicePkgs.apps; [
      # marketplace
	  # ncsVisualizer
    ];
  };


#--------------------------PAQUETES--------------------------
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
#basicos
    github-cli
    vim 
    wget curl 
    hyprlock hyprpaper rofi wev
    brightnessctl
    efibootmgr
#me esta llegando al huevo q no se actualice correctamente
    waybar
    docker-compose             #no lo utilizo ni creo hacerlo este ciclo
#virtualisacion
    dnsmasq
# juego 
	heroic
  ];
#------------------------------------------------------------

  environment.shellAliases = {
  };

#------------------------------------------------------------
##     AUDIO
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true; 
  };
# BRILLO
  services.udev.packages = [ pkgs.swayosd ];
# BATERIA
  services.tlp = {
    enable = true;
  };

##     BLUETOOTH
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;  # No encender BT automáticamente al iniciar/resumir

  # Guardar y restaurar el estado del Bluetooth al suspender/resumir
  systemd.services.bluetooth-suspend = {
    description = "Guardar estado de Bluetooth antes de suspender y restaurarlo al resumir";
    before = [ "sleep.target" ];
    wantedBy = [ "sleep.target" ];
    unitConfig = {
      StopWhenUnneeded = true;
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.util-linux}/bin/rfkill list bluetooth | ${pkgs.gnugrep}/bin/grep -q \"Soft blocked: yes\" && echo blocked > /tmp/bt-state || echo unblocked > /tmp/bt-state'";
      ExecStop  = "${pkgs.bash}/bin/bash -c 'if [ \"$(cat /tmp/bt-state 2>/dev/null)\" = \"unblocked\" ]; then ${pkgs.util-linux}/bin/rfkill unblock bluetooth; else ${pkgs.util-linux}/bin/rfkill block bluetooth; fi'";
    };
  };

##       FILES
  services.gvfs.enable = true; # Montar discos y soporte de papelera
  services.tumbler.enable = true; # Soporte para miniaturas


##     STEAM
hardware.graphics = {
  enable = true;
  enable32Bit = true;
  extraPackages = with pkgs; [
    rocmPackages.clr.icd
  ];
};
programs.steam = {
  enable = true;
  remotePlay.openFirewall = true; # Opcional: Abre puertos para Remote Play
  dedicatedServer.openFirewall = true; # Opcional: Abre puertos para servidores
  localNetworkGameTransfers.openFirewall = true;
};
hardware.steam-hardware.enable = true;


# Además, abre estos puertos UDP específicos que usa L4D2
networking.firewall = {
  enable = true;
  allowedUDPPorts = [ 27015 27016 27031 27036 ];
  allowedTCPPorts = [ 5000 5173 8080 8081 8082 27036 27037 ];
};

##    GRAFICA (NVIDIA propietario + PRIME offload)
services.xserver.videoDrivers = [ "nvidia" "amdgpu" ];

hardware.nvidia = {
  modesetting.enable = true;
  powerManagement.enable = true;         # Suspend/resume sin glitches
  powerManagement.finegrained = true;    # Apaga la GPU cuando no se usa (ahorra batería)
  open = false;                          # Driver propietario cerrado (mejor rendimiento)
  nvidiaSettings = false;                # No necesitamos nvidia-settings en Wayland

  prime = {
    offload = {
      enable = true;
      enableOffloadCmd = true;           # Habilita el comando `nvidia-offload`
    };
    amdgpuBusId = "PCI:6:0:0";           # Vega integrada (06:00.0)
    nvidiaBusId = "PCI:1:0:0";           # RTX 3050 (01:00.0)
  };
};

##    GAMEMODE (optimiza CPU governor, nice, scheduler al jugar)
programs.gamemode = {
  enable = true;
  settings = {
    general = {
      softrealtime = "auto";
      renice = 10;
    };
    gpu = {
      apply_gpu_optimisations = "accept-responsibility";
      gpu_device = 1;
    };
  };
};

##    DOCKER
hardware.nvidia-container-toolkit.enable = true; # antes virtualisation.docker.enableNvidia (deprecado)
virtualisation.docker.enable = true;

##    VIRTUALIZACION
  virtualisation.libvirtd = {
    enable = true;

    qemu = {
      package = pkgs.qemu_kvm;
    };
  };

  programs.virt-manager.enable = true;
  networking.firewall.trustedInterfaces = [ "virbr0" ];


##     FUENTES
  fonts.fontconfig.enable = true;
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.ubuntu
    nerd-fonts.ubuntu-mono
    font-awesome
#para instalar la fuente q permite ver los iconos del rofi powermenu debo descargarla del repo https://github.com/adi1090x/rofi/blob/master/fonts/Icomoon-Feather.ttf y pegarla en ~/.local/share/fonts/
    terminus_font
  ];








  #para que nixos pueda ejecutar binarios externos (mason, minecraft-launcher)
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    glib gtk3 gdk-pixbuf pango cairo atk at-spi2-atk
    nss nspr dbus expat libdrm mesa libgbm alsa-lib libpulseaudio
    libx11 libxcomposite libxdamage libxext
    libxfixes libxrandr libxcb libxcursor
    libxi libxtst libxrender libxkbcommon
    libGL openal libsecret zlib curl cups
  ];



##    KERNEL GAMING OPTIMIZATIONS
  boot.kernel.sysctl = {
    "vm.swappiness" = 10;                  # Menos swap = menos stuttering en juegos
    "vm.max_map_count" = 2147483642;       # Requerido por CS2 y muchos juegos
  };

#NO TOCAR
  nix.settings.auto-optimise-store = true;
  system.stateVersion = "25.11";
}




