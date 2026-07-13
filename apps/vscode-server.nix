{ config, pkgs, ... }:

{
  # =========================================================================
  # CONFIGURATION DE CODE-SERVER (VS CODE EN LIGNE)
  # =========================================================================
  services.code-server = {
    enable = true;
    host = "0.0.0.0"; # Permet l'accès depuis tout ton réseau local
    port = 3000;       # Port d'accès dans ton navigateur
    auth = "none";
    # Dossier par défaut où s'ouvriront tes projets de dev
    userDataDir = "/var/lib/mon-lab/vscode-workspace";
  };

  # --- PAQUETS COMPLÉMENTAIRES POUR LE SYSTÈME ---
  # Installer Python et Git ici est ultra-léger et ne fera pas ramer le switch
  environment.systemPackages = with pkgs; [
    python3
    git
  ];

  # Ouverture automatique du port 3000 dans le pare-feu NixOS
  networking.firewall.allowedTCPPorts = [ 3000 ];

  # =========================================================================
  # CREATION ET DROITS AUTOMATIQUES DU DOSSIER WORKSPACE
  # =========================================================================
  systemd.tmpfiles.rules = [
    # Assure que le dossier parent appartient au groupe users
    "d /var/lib/mon-lab 0755 root users - -"
    # Donne la propriété complète du dossier de travail au service de code-server
    "d /var/lib/mon-lab/vscode-workspace 0775 alain users - -"
  ];
}
