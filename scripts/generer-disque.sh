{ config, pkgs, ... }:

let
  # On encapsule notre script Bash interactif dans un paquet Nix
  genereDisqueScript = pkgs.writeShellApplication {
    name = "genere-disque"; # Le nom de la commande à taper dans le terminal

    # On s'assure que le script a accès à ces outils essentiels, peu importe le PATH de l'utilisateur
    runtimeInputs = with pkgs; [ 
      coreutils  # Pour mkdir, chown, head, etc.
      util-linux # Pour lsblk
      gnugrep    # Pour trier ou filtrer si besoin
    ];

    text = ''
      echo "=== 🔍 Détection de vos disques et partitions ==="
      echo ""
      lsblk -o NAME,FSTYPE,SIZE,LABEL,UUID,MOUNTPOINTS

      echo ""
      echo "👉 Entrez le nom de la partition à monter (ex: sdb1, nvme1n1p1) :"
      read -r PARTITION

      # Recherche sécurisée du périphérique
      DEV_PATH="/dev/$PARTITION"
      if [ ! -b "$DEV_PATH" ]; then
        echo "❌ Erreur : Le périphérique $DEV_PATH n'existe pas ou n'est pas un disque."
        exit 1
      fi

      # Récupération de l'UUID
      UUID=$(lsblk -no UUID "$DEV_PATH" | head -n 1)

      if [ -z "$UUID" ]; then
        echo "❌ Impossible de trouver l'UUID pour la partition $PARTITION."
        exit 1
      fi

      echo "👉 Entrez le point de montage souhaité (par défaut : /mnt/donnees) :"
      read -r MOUNTPOINT
      MOUNTPOINT=''${MOUNTPOINT:-/mnt/donnees} # Notez le double échappement de l'apostrophe propre à Nix

      # Génération sécurisée du fichier NixOS dans /etc/nixos/
      # On utilise sudo tee pour écrire proprement avec les droits root
      cat <<EOF | sudo tee /etc/nixos/disque-externe.nix > /dev/null
{ config, pkgs, ... }:

{
  fileSystems."$MOUNTPOINT" = {
    device = "/dev/disk/by-uuid/$UUID";
    fsType = "auto";
    options = [ 
      "users"
      "nofail"
      "x-systemd.device-timeout=5s"
    ];
  };

  system.activationScripts.permissionsDisqueExterne = {
    text = \'\'
      mkdir -p $MOUNTPOINT
      chown -R alain:users $MOUNTPOINT
    \'\';
  };
}
EOF

      echo ""
      echo "✅ Fichier /etc/nixos/disque-externe.nix généré avec succès !"
      echo "Il cible le disque d'UUID : $UUID"
      echo "Montage prévu sur : $MOUNTPOINT"
      echo ""
      echo "Étape suivante :"
      echo "1. Ajoutez './disque-externe.nix' dans le bloc 'imports' de votre /etc/nixos/configuration.nix."
      echo "2. Lancez 'sudo nixos-rebuild switch' pour activer le montage !"
    '';
  };
in
{
  # On injecte le script directement dans les paquets système globaux de votre NixOS
  environment.systemPackages = [
    genereDisqueScript
  ];
}
