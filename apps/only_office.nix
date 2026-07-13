{ config, pkgs, ... }:

{
  # =========================================================================
  # AUTOMATISATION DU SECRET JWT (SCRIPT DE PRÉ-DÉMARRAGE)
  # =========================================================================
  systemd.services.docker-onlyoffice-docs = {
    preStart = ''
      # Crée le dossier des secrets s'il n'existe pas
      mkdir -p /var/lib/secrets
      
      # Si le fichier de clé JWT n'existe pas, on le génère automatiquement
      if [ ! -f /var/lib/secrets/onlyoffice-jwt ]; then
        echo "JWT_SECRET=$(openssl rand -hex 32)" > /var/lib/secrets/onlyoffice-jwt
        chmod 600 /var/lib/secrets/onlyoffice-jwt
        echo "Clé JWT OnlyOffice générée avec succès."
      fi
    '';
  };

  # =========================================================================
  # CONTENEUR DOCKER ONLYOFFICE DOCS
  # =========================================================================
  virtualisation.oci-containers.containers."onlyoffice-docs" = {
    image = "onlyoffice/documentserver:latest";
    
    # Charge automatiquement le fichier d'environnement qu'on vient de valider
    environmentFiles = [
      /var/lib/secrets/onlyoffice-jwt
    ];

    ports = [
      "8088:80" # Redirige le port 80 du conteneur sur le port 8088 de ton NixOS
    ];

    volumes = [
      "/var/lib/onlyoffice/logs:/var/log/onlyoffice"
      "/var/lib/onlyoffice/data:/var/www/onlyoffice/Data"
      "/var/lib/onlyoffice/lib:/var/lib/onlyoffice"
      "/var/lib/onlyoffice/fonts:/usr/share/fonts/truetype/custom"
    ];
  };

  # Ouverture du port 8088 dans le pare-feu
  networking.firewall.allowedTCPPorts = [ 8088 ];
}
