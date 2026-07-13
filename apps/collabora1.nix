{ config, pkgs, ... }:

{
  services.collabora-online = {
    enable = true;
    port = 9980; # facultatif, c'est généralement la valeur par défaut
  };
}
