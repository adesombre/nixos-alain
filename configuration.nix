# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports = [ 
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
#    ./apps/disque.nix
    ./apps/gestion-energie.nix
    ./apps/git.nix
    ./apps/wireguard.nix
    ./apps/home-assistant.nix
    ./apps/ollama.nix
    ./apps/openwebui.nix
    ./apps/paperwork.nix
    ./apps/paperless.nix
    ./apps/vscode-server.nix
    ./apps/postgresql.nix
    ./apps/redis.nix
    ./apps/only_office.nix
    # ./apps/mariadb.nix # Supprimé définitivement pour éviter le conflit MySQL
    ./apps/nextcloud2.nix
  ];

  # =========================================================================
  # CONFIGURATION DU BOOTLOADER (Version UEFI systemd-boot Multi-boot)
  # =========================================================================
  boot.loader = {
    # 1. Active systemd-boot (idéal pour le multi-boot UEFI moderne)
    systemd-boot = {
      enable = true;
      # Active l'éditeur de paramètres au démarrage (permet de réparer le système au boot)
      editor = true; 
      # Limite le nombre de générations NixOS affichées pour ne pas saturer l'écran
      configurationLimit = 10;
    };

    # 2. Permet de modifier l'ordre ou de voir les autres partitions UEFI au boot
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot"; # Assure-toi que cela pointe vers ta partition EFI partagée
    };
  };
  # =========================================================================
  # INITIALISATION DES SECRETS AU DEMARRAGE DU SYSTEME
  # =========================================================================
  systemd.services.init-secrets = {
    description = "Vérification et génération des secrets des applications";
    wantedBy = [ "multi-user.target" ];
    # S'assure que le script s'exécute AVANT Docker et PHP-FPM
    before = [ "docker.service" "phpfpm-nextcloud.service" ];
    
    path = [ pkgs.openssl pkgs.coreutils pkgs.bash ];
    
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "/etc/nixos/scripts/install-secret.sh";
      RemainAfterExit = true;
    };
  };
  # =========================================================================
  # CONFIGURATION RÉSEAU ET SYSTÈME
  # =========================================================================
  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "fr_FR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # =========================================================================
  # INTERFACE GRAPHIQUE ET MATÉRIEL
  # =========================================================================
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "fr";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "fr";
  
  # Activer le support des scanners (SANE)
  hardware.sane.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # =========================================================================
  # COMPTES UTILISATEURS ET PACKAGES GLOBAL
  # =========================================================================
  users.users."alain" = {
    isNormalUser = true;
    description = "alain";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      # thunderbird
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  # =========================================================================
  # ALIAS DE COMMANDES PERSONNALISÉS (AVEC REBUILDS ET GIT AUTOMATIQUE)
  # =========================================================================
  environment.shellAliases = {
    # Synchronise, compile, et pousse ta config proprement
    nix-switch = "cd /etc/nixos && git pull && git add -A && sudo nixos-rebuild switch --flake .#nixos && git commit -m \"Mise à jour infra du $(date +%d-%m-%Y)\" && git push";
  };

  environment.systemPackages = with pkgs; [
    # vim
    # wget
  ];

  # Active les fonctionnalités expérimentales nécessaires pour les Flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];  

  # Version de build initiale
  system.stateVersion = "26.05"; 
}
