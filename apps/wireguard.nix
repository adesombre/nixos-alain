{ config, pkgs, ... }:

{
  # 1. Configuration de l'interface WireGuard
  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.0.0.2/24" ];
    listenPort = 51820;

    # Emplacement de la clé privée
    privateKeyFile = "/var/lib/wireguard/freebox.key";

    peers = [
      {
        publicKey = "Tw/MqBvifw8zQ05qa6S1sQtx6ZWgSU0+sGjAZXPdRXA=";
        allowedIPs = [ "192.168.1.0/24" "10.0.0.1/32" ];
        endpoint = "82.66.199.179:51820";
        persistentKeepalive = 25;
      }
    ];
  };

  # 2. Sécurisation et initialisation automatique du dossier
  systemd.services.wireguard-setup = {
    description = "Initialisation et sécurisation du dossier WireGuard";
    before = [ "wireguard-wg0.service" ];
    wantedBy = [ "multi-user.target" ];

    script = ''
      # Création du dossier s'il n'existe pas
      if [ ! -d /var/lib/wireguard ]; then
        mkdir -p /var/lib/wireguard
      fi

      # Si le fichier n'existe pas, on crée un fichier temporaire pour éviter le plantage
      if [ ! -f /var/lib/wireguard/freebox.key ]; then
        echo "A_REMPLIR_AVEC_TA_CLE_PRIVEE" > /var/lib/wireguard/freebox.key
      fi

      # Droits d'accès stricts
      chown -R root:root /var/lib/wireguard
      chmod 700 /var/lib/wireguard
      chmod 600 /var/lib/wireguard/freebox.key
    '';

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
  };
}
