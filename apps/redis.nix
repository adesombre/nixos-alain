{ config, pkgs, ... }:

{
  services.redis.servers."nextcloud" = {
    enable = true;
    port = 6379;
    # On écoute uniquement en local pour la sécurité
    bind = "127.0.0.1"; 
  };
}
