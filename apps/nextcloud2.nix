{ config, pkgs, ... }:

{
  # services.mysql.enable = false;
  # 1. Activation et configuration de Nextcloud
  services.nextcloud = {
    enable = true;
    hostName = "nextcloud.local";
    package = pkgs.nextcloud33;

    # Utilisation d'une base de données PostgreSQL locale gérée par NixOS via Socket (sans mot de passe)
    database.createLocally = true;

    config = {
      adminuser = "alain";
      # Emplacement du mot de passe Administrateur
      adminpassFile = "/var/lib/nextcloud/secrets/admin-pass";
      
      # Configuration de la base de données via Socket
      dbtype = "pgsql";
      dbuser = "nextcloud";
      dbname = "nextcloud";
    };

    # Configuration des paramètres supplémentaires (App Office / JWT)
    settings = {
      "onlyoffice" = {
        "jwt_secret_file" = "/var/lib/nextcloud/secrets/office-secret";
      };
    };
  };

  # 2. Sécurisation et génération automatique des secrets en arrière-plan
  systemd.services.nextcloud-setup = {
    description = "Initialisation et sécurisation des secrets Nextcloud et Office";
    before = [ "nextcloud-init.service" "postgresql.service" ];
    wantedBy = [ "multi-user.target" ];

    script = ''
      # Création du dossier des secrets s'il n'existe pas
      if [ ! -d /var/lib/nextcloud/secrets ]; then
        mkdir -p /var/lib/nextcloud/secrets
      fi

      # Si le mot de passe admin n'existe pas, on met une valeur temporaire sécurisée
      if [ ! -f /var/lib/nextcloud/secrets/admin-pass ]; then
        tr -dc 'a-zA-Z0-9' < /dev/urandom | head -c 24 > /var/lib/nextcloud/secrets/admin-pass
      fi

      # Génération automatique du secret JWT Office (64 car.) si absent
      if [ ! -f /var/lib/nextcloud/secrets/office-secret ]; then
        tr -dc 'a-zA-Z0-9' < /dev/urandom | head -c 64 > /var/lib/nextcloud/secrets/office-secret
      fi

      # Application stricte des permissions et des propriétaires
      chown -R nextcloud:nextcloud /var/lib/nextcloud/secrets
      chmod 700 /var/lib/nextcloud/secrets
      chmod 600 /var/lib/nextcloud/secrets/admin-pass
      chmod 600 /var/lib/nextcloud/secrets/office-secret
    '';

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
