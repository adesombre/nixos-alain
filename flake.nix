{
  description = "Configuration système Flake d'Alain";

  inputs = {
    # On cible la version stable actuelle (26.05) pour ton système
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
  };

  outputs = { self, nixpkgs, ... }@inputs: {
    # "nixos" doit correspondre exactement au networking.hostName de ta config
    nixosConfigurations."nixos" = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      
      modules = [
        # On injecte ton fichier de configuration actuel
        ./configuration.nix
      ];
    };
  };
}
