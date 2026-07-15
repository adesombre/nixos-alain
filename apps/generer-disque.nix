{ config, pkgs, ... }:

let
  genereDisqueScript = pkgs.writeShellApplication {
    name = "genere-disque";

    runtimeInputs = with pkgs; [ 
      coreutils  
      util-linux 
      gnugrep    
      gawk
    ];

    text = ''
      clear
      echo "=================================================="
      echo "      🛠️  NIXOS HARDWARE & DISK GENERATOR         "
      echo "=================================================="
      echo ""

      # 1. DÉTECTION DU BOOTLOADER
      echo "=== 🖥️ 1. Détection du mode de démarrage (Bootloader) ==="
      if [ -d "/sys/firmware/efi" ]; then
        echo "➜ Mode détecté : UEFI (Moderne)"
        echo "➜ Recommandation : Utiliser systemd-boot"
        echo ""
        BOOT_CONFIG="boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;"
      else
        # Récupère le premier disque physique de la machine (ex: /dev/sda ou /dev/nvme0n1)
        PROBABLE_DISK=$(lsblk -dpno NAME | head -n 1)
        echo "➜ Mode détecté : BIOS / Legacy (Ancien)"
        echo "➜ Recommandation : Utiliser GRUB installé sur le disque principal ($PROBABLE_DISK)"
        echo ""
        BOOT_CONFIG="boot.loader.grub.enable = true;
  boot.loader.grub.device = \"$PROBABLE_DISK\";"
      fi

      echo "--------------------------------------------------"
      echo ""

      # 2. DÉTECTION DES DISQUES
      echo "=== 🔍 2. Détection de vos disques et partitions ==="
      echo ""
      lsblk -o NAME,FSTYPE,SIZE,LABEL,UUID,MOUNTPOINTS
      echo ""

      echo "👉 Entrez le nom de la partition à monter (ex: sdb1, nvme1n1p1) :"
      read -r PARTITION

      DEV_PATH="/dev/$PARTITION"
      if [ ! -b "$DEV_PATH" ]; then
        echo "❌ Erreur : Le périphérique $DEV_PATH n'existe pas ou n'est pas un bloc valide."
        exit 1
      fi

      UUID=$(lsblk -no UUID "$DEV_PATH" | head -n 1)

      if [ -z "$UUID" ]; then
        echo "❌ Impossible de trouver l'UUID pour la partition $PARTITION."
        exit 1
      fi

      echo "👉 Entrez le point de montage souhaité (par défaut : /mnt/donnees) :"
      read -r MOUNTPOINT
      MOUNTPOINT=''${MOUNTPOINT:-/mnt/donnees}

      # 3. GÉNÉRATION DU MODULE DE MONTAGE DE DISQUE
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
      echo "=================================================="
      echo "🎉 CONFIGURATION GÉNÉRÉE AVEC SUCCÈS !"
      echo "=================================================="
      echo ""
      echo "1️⃣  Pour le disque ($PARTITION) :"
      echo "   Fichier créé : /etc/nixos/disque-externe.nix"
      echo "   -> Ajoutez './disque-externe.nix' dans les 'imports' de votre configuration.nix"
      echo ""
      echo "2️⃣  Pour votre Bootloader (Détecté automatiquement) :"
      echo "   Vérifiez que votre fichier /etc/nixos/configuration.nix contient bien ces lignes :"
      echo ""
      echo "$BOOT_CONFIG"
      echo ""
      echo "--------------------------------------------------"
      echo "Une fois terminé, lancez : sudo nixos-rebuild switch"
    '';
  };
in
{
  environment.systemPackages = [
    genereDisqueScript
  ];
}
