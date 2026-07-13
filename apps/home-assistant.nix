{ config, pkgs, ... }:

{
  # On s'assure que Docker est activé sur le système
  virtualisation.docker.enable = true;

  # Configuration du conteneur Home Assistant
  virtualisation.oci-containers.containers.homeassistant = {
    image = "ghcr.io/home-assistant/home-assistant:stable";
    
    volumes = [
      "/var/lib/homeassistant:/config"
      # Solution : On lie un dossier de ton choix sur NixOS au dossier /backup attendu par Home Assistant
      "/var/lib/homeassistant/backups:/backup"
    ];
    
    environment = {
      TZ = "Europe/Paris";
    };
    
    extraOptions = [
      "--network=host"      # Indispensable pour la découverte des objets connectés
      "--user=1000:1000"    # Force le conteneur à utiliser ton utilisateur alain (évite les bugs chown)
    ];
  };

  # Ajout de tes utilitaires système
  environment.systemPackages = with pkgs; [
    htop
    ncdu
  ];
}
