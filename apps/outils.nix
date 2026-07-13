
# /etc/nixos/outils.nix
{config, pkgs, ... }:{

  # on liste les paquets que l'on veut installer
 environment.systemPackages = [
   pkgs.htop
   pkgs.git
   pkgs.curl
   pkgs.tmux
   pkgs.filezilla
   pkgs.deep-translator
   pkgs.bash
];

}
