{ config, pkgs, ... }:

{
  fileSystems."/mnt/donnees" = {
    device = "/dev/disk/by-uuid/932020c0-4de6-46de-84d9-292ec0d43bb1";
    fsType = "auto";
    options = [ 
      "users"
      "nofail"
      "x-systemd.device-timeout=5s"
    ];
  };

  system.activationScripts.permissionsDisqueExterne = {
    text = \'\'
      mkdir -p /mnt/donnees
      chown -R alain:users /mnt/donnees
    \'\';
  };
}
