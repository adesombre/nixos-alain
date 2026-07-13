{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  buildInputs = [
    pkgs.nikto
    pkgs.nmap
    pkgs.socat
  ];

  shellHook = ''
    echo "Bienvenue dans ton shell d'analyse réseau personnalisé !"
  '';
}
