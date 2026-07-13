{ config, pkgs, ... }:

{
  # S'assure que Docker est bien actif sur le système
  virtualisation.docker.enable = true;

  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      onlyoffice-docs = {
        image = "onlyoffice/documentserver:latest";
        
        # Exposition du port 8080 sur l'hôte vers le port 80 du conteneur
        ports = [ "8080:80" ]; 

        # Configuration de la sécurité JWT
        environment = { 
          JWT_HEADER = "Authorization"; 
        };
        environmentFiles = [ "/var/lib/secrets/onlyoffice-jwt" ];

        # --- CENTRALISATION DES VOLUMES ---
        volumes = [
          "/var/lib/mon-lab/onlyoffice/logs:/var/log/onlyoffice"
          "/var/lib/mon-lab/onlyoffice/data:/var/www/onlyoffice/Data"
        ];
      };
    };
  };

  # Autorise le port 8080 à travers le pare-feu NixOS
  networking.firewall.allowedTCPPorts = [ 8080 ];

  # --- RACCORDEMENT SYSTEMD ---
  # On garde le lien d'ordre sans redéfinir tout le service
  systemd.services.docker-onlyoffice-docs = {
    after = [ "prepare-emplacement-commun.service" ];
    wants = [ "prepare-emplacement-commun.service" ];
  };
}
