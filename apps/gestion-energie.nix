{ config, pkgs, ... }:

{
  # =========================================================================
  # CONFIGURATION POUR EMPECHER LA VEILLE ET L'EXTINCTION DE L'ECRAN
  # =========================================================================

  # 1. Désactive la mise en veille au niveau de systemd (fermeture capot, bouton, etc.)
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # 2. Configuration pour la gestion de l'alimentation (Syntaxe moderne NixOS 26.05+)
  services.logind = {
    lidSwitch = "ignore";           # Ignore la fermeture du capot
    lidSwitchExternalPower = "ignore";
    settings = {
      Login = {
        IdleAction = "ignore";
        HandlePowerKey = "ignore";
      };
    };
  };

  # 3. Empêcher l'extinction de l'écran et la mise en veille X11 / Wayland
  services.xserver.displayManager.gdm.autoSuspend = false;
  
  # Option de ligne de commande du noyau pour empêcher le moniteur de passer en veille (DPMS)
  boot.kernelParams = [ "consoleblank=0" ];
}
