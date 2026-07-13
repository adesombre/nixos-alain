{ config, pkgs, ... }:

{
  # =========================================================================
  # CONFIGURATION DE PAPERLESS-NGX (GESTION DOCUMENTAIRE)
  # =========================================================================

  services.paperless = {
    enable = true;
    address = "0.0.0.0"; # Écoute sur tout le réseau local
    port = 2810;         # Port d'accès à l'interface web

    # Emplacement principal de l'application
    dataDir = "/var/lib/mon-lab/paperless/data";
    mediaDir = "/var/lib/mon-lab/paperless/media";

    # Dossier où tu déposes tes PDF à consommer/scanner automatiquement
    consumptionDir = "/var/lib/mon-lab/paperless/consume";

    # Configuration des variables d'environnement de l'application
    settings = {
      PAPERLESS_OCR_LANGUAGE = "fra+eng"; # Reconnaissance de texte en Français et Anglais
      PAPERLESS_TIME_ZONE = "Europe/Paris";
      PAPERLESS_URL = "http://192.168.1.158:2810";
      
      # Permissions automatiques sur les fichiers consommés
      PAPERLESS_CONSUMPTION_DIR_ALLOWED_EXTENSIONS = ".pdf,.jpg,.jpeg,.png";
    };
  };

  # Création automatique des dossiers sur le disque s'ils n'existent pas
  systemd.tmpfiles.rules = [
    "d /var/lib/mon-lab/paperless/data 0750 paperless paperless -"
    "d /var/lib/mon-lab/paperless/media 0750 paperless paperless -"
    "d /var/lib/mon-lab/paperless/consume 0775 paperless paperless -"
  ];

  # Ouverture automatique du port dans le pare-feu NixOS
  networking.firewall.allowedTCPPorts = [ 2810 ];
}
