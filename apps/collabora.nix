{ config, pkgs, ... }:

{
  virtualisation.oci-containers = {
    backend = "podman";
    containers = {
      # Vous pouvez garder onlyoffice ou le remplacer par celui-ci :
      collabora-code = {
        image = "collabora/code:latest";
        
        ports = [ "0.0.0.0:9980:9980" ];

        environment = {
          # Permet d'accepter les connexions venant de votre Nextcloud
          # Le double anti-slash protège les points de l'IP pour l'expression régulière
          domain = "http://192\\.168\\.1\\.158";
          
          # Indispensable si vous n'avez pas de certificat SSL configuré en local sur ce port
          extra_params = "--o:ssl.enable=false --o:ssl.termination=false";
        };
      };
    };
  };
}
