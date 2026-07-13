{ config, pkgs, ... }: {

  environment.systemPackages = [
    pkgs.paperwork
  ];

  hardware.sane = {
    enable = true;
    # On force NixOS à intégrer explicitement sane-airscan
    extraBackends = [ pkgs.sane-airscan ];
  };

  # Configuration AirScan avec le chemin eSCL HTTPS validé par ton curl
  environment.etc."sane.d/airscan.conf".text = ''
    [options]
    timeout = 60

    [devices]
    "Epson_ET_3850" = https://192.168.1.141:443/eSCL/
  '';
}
