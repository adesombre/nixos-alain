{ config, pkgs, ... }:

{
  # 1. Empêcher la veille générale du système (CPU / RAM)
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # 2. Gestion du capot de l'ordinateur portable (Laptop)
  services.logind = {
    lidSwitch = "ignore";
    lidSwitchExternalPower = "ignore";
    lidSwitchDocked = "ignore";
  };

  # 3. Éteindre l'écran après inactivité (Économie d'énergie)
  boot.kernelParams = [ "consoleblank=600" ]; # 10 minutes pour la console TTY

  services.xserver.serverLayoutSection = ''
    Section "ServerFlags"
      Option "StandbyTime" "10"
      Option "SuspendTime" "10"
      Option "OffTime" "10"
      Option "BlankTime" "10"
    EndSection
  '';

  # 4. Prévenir la mise en veille des disques (Remplacement de hdparm)
  # Nous installons hdparm globalement pour que vous l'ayez en ligne de commande,
  # et nous utilisons udev pour configurer les disques dès qu'ils sont détectés.
  environment.systemPackages = [ pkgs.hdparm ];

  # Règle udev : configure la gestion d'alimentation (APM) au maximum 
  # et désactive le spin-down (veille) pour TOUS les disques durs non-SSD (sd*)
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", RUN+="${pkgs.hdparm}/bin/hdparm -B 255 -S 0 /dev/%k"
  '';
}
