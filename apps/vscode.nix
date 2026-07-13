# /etc/nixos/vscode.nix
{ config, pkgs, ... }: {

  # 1. Autoriser les paquets propriétaires (requis pour VS Code officiel et ses extensions)
  nixpkgs.config.allowUnfree = true;

  # 2. Installation de Python et des outils de développement globaux
  environment.systemPackages = [
    pkgs.python3          # L'interpréteur Python 3 standard
    pkgs.python3Packages.pip # Le gestionnaire de paquets Python
    pkgs.black            # Formateur de code Python (optionnel mais très recommandé)
    
    # 3. Installation et configuration de VS Code avec ses extensions
    (pkgs.vscode-with-extensions.override {
      vscode = pkgs.vscode;
      vscodeExtensions = with pkgs.vscode-extensions; [
        ms-python.python          # L'extension Python officielle de Microsoft
        ms-python.vscode-pylance  # L'assistant d'autocomplétion ultra-rapide
        bbenoist.nix              # Coloration syntaxique pour tes fichiers .nix (super pratique !)
      ];
    })
  ];
}
