# Ce module est une fonction qui attend deux paramètres personnalisés
{ cheminDuDisque, pointDeMontage }:

{ config, pkgs, ... }:

{
  fileSystems."${pointDeMontage}" = {
    # C'est ici que votre choix est injecté dynamiquement
    device = cheminDuDisque; 
    
    # Options de détection automatique du système de fichiers (ext4, ntfs, btrfs, vfat...)
    fsType = "auto"; 
    
    options = [ 
      "users"
      "nofail" # Indispensable pour un disque externe ou optionnel
      "x-systemd.device-timeout=5s"
    ];
  };

  # Script automatisé pour créer le dossier cible et donner les droits à votre session alain
  system.activationScripts.permissionsDisqueFlexible = {
    text = ''
      mkdir -p ${pointDeMontage}
      chown -R alain:users ${pointDeMontage}
    '';
  };
}
