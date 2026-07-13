{ config, pkgs, ... }:

{
  services.ollama = {
    enable = true;
    host = "0.0.0.0";
    port = 11434;
    openFirewall = true; # <--- AJOUTEZ CETTE LIGNE (Autorise le pare-feu pour Ollama)
  };

  environment.systemPackages = with pkgs; [
    ollama
  ];
}
