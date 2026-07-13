#!/usr/bin/env bash

echo "=================================================="
echo "   Assistant d'installation de disque - Mon Lab   "
echo "=================================================="
echo ""

# 1. Lister les disques et partitions disponibles pour t'aider à choisir
echo "Voici les disques et partitions détectés sur le système :"
lsblk -o NAME,FSTYPE,SIZE,MOUNTPOINTS,LABEL
echo ""

# 2. Demander interactivement à l'utilisateur de choisir
read -p "Entrez le nom de la partition à associer (ex: sdb1 ou sdc1) : " CHOIX_DISQUE

# Vérifier si le périphérique existe bien
if [ ! -b "/dev/$CHOIX_DISQUE" ]; then
    echo "❌ Erreur : /dev/$CHOIX_DISQUE n'existe pas ou n'est pas un bloc valide."
    exit 1
fi

# 3. Récupérer l'UUID unique de cette partition
UUID_DETECTE=$(blkid -o value -s UUID "/dev/$CHOIX_DISQUE")

if [ -z "$UUID_DETECTE" ]; then
    echo "❌ Impossible de lire l'UUID de /dev/$CHOIX_DISQUE. Vérifiez qu'il est bien formaté (ext4, btrfs, etc.)."
    exit 1
fi

echo ""
echo "✅ Partition sélectionnée : /dev/$CHOIX_DISQUE"
echo "📌 UUID détecté : $UUID_DETECTE"
echo ""

# 4. Proposer l'action de montage
read -p "Voulez-vous configurer ce disque comme stockage principal pour /var/lib/mon-lab ? (y/n) : " CONFIRM
if [[ "$CONFIRM" =~ ^[YyOuou]$ ]]; then
    
    # Création d'un mini-fichier de configuration dynamique que disque.nix va lire
    sudo mkdir -p /var/lib/mon-lab-config
    echo "$UUID_DETECTE" | sudo tee /var/lib/mon-lab-config/active_disk_uuid > /dev/null
    
    echo ""
    echo "💾 Configuration enregistrée !"
    echo "Appliquez les changements avec : sudo nixos-rebuild switch"
else
    echo "❌ Opération annulée."
fi
