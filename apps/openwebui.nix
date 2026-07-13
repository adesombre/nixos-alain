{ config, pkgs, ... }:

{
  virtualisation.docker.enable = true;

  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      open-webui = {
        image = "ghcr.io/open-webui/open-webui:main";
        ports = [ "8087:8080" ];
        volumes = [ "open-webui:/app/backend/data" ];
        environment = {
          # On utilise l'adresse standard que Docker sait mapper vers la machine hôte
          "OLLAMA_BASE_URL" = "http://host.docker.internal:11434"; 
          "WEBUI_AUTH" = "true";
        };
        # Cet argument est la clé : il explique à Docker comment lier 'host.docker.internal' à votre système NixOS
        extraOptions = [ "--add-host=host.docker.internal:host-gateway" ];
      };
    };
  };
}
