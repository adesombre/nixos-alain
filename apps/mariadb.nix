{ config, pkgs, ... }:

{
  services.mysql = {
    enable = true;
    package = pkgs.mariadb; # Utilise l'équivalent MariaDB de MySQL
    ensureDatabases = [ "nextcloud_db" ];
    ensureUsers = [
      {
        name = "nextcloud_user";
        ensurePermissions = {
          "nextcloud_db.*" = "ALL PRIVILEGES";
        };
      }
    ];
  };
}
