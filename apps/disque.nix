{ config, pkgs, ... }:

{
  systemd.services.prepare-emplacement-commun = {
    description = "Gestion du stockage centralisé (Initialisation Légère)";
    wantedBy = [ "multi-user.target" ];
    
    path = [ 
      pkgs.coreutils     # pour mkdir, cat, chmod
      pkgs.util-linux    # pour mount, mountpoint
    ];

    script = ''
      # 1. On crée uniquement la racine locale si aucun disque n'est là
      mkdir -p /var/lib/mon-lab

      # 2. Vérification et montage du disque externe sélectionné
      if [ -f /var/lib/mon-lab-config/active_disk_uuid ]; then
        TARGET_UUID=$(cat /var/lib/mon-lab-config/active_disk_uuid)
        DISK_PATH="/dev/disk/by-uuid/$TARGET_UUID"

        if [ -b "$DISK_PATH" ]; then
          echo "Le disque configuré ($TARGET_UUID) est présent."
          if ! mountpoint -q /var/lib/mon-lab; then
            mount "$DISK_PATH" /var/lib/mon-lab
            echo "Disque monté avec succès."
          fi
        else
          echo "⚠️ Disque absent ! Repli sur le stockage local de secours."
        fi
      fi

      # 3. Création simple des dossiers de base (SANS écraser ni modifier le contenu existant)
      mkdir -p /var/lib/mon-lab/nextcloud
      mkdir -p /var/lib/mon-lab/home-assistant
      mkdir -p /var/lib/mon-lab/onlyoffice/data
      mkdir -p /var/lib/mon-lab/onlyoffice/logs

      # On donne juste les droits d'accès à la racine, PAS aux sous-fichiers des applications
      chmod 755 /var/lib/mon-lab
    '';

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
