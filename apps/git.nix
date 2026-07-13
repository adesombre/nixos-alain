{ config, pkgs, ... }:

{
  # 1. Installation de Git sur le système
  environment.systemPackages = [
    pkgs.git
  ];

  # 2. Configuration globale de Git
  programs.git = {
    enable = true;
    config = {
      user = {
        name = "alaindesombre";
        email = "alaindesombre@gmail.com"; # À adapter avec ton vrai mail si tu veux pousser sur GitHub
      };
      init = {
        defaultBranch = "main";
      };
      safe = {
        # Évite les erreurs de permissions Git quand on manipule /etc/nixos en sudo
        directory = "/etc/nixos";
      };
    };
  };
}
