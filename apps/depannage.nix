{ config, pkgs, lib, ... }:

{
  # =========================================================================
  # CONFIGURATION DE DÉPANNAGE ET D'ISOLATION (CORRIGÉE)
  # =========================================================================

  # 1. Force la désactivation du service de stockage qui posait problème
  systemd.services.prepare-emplacement-commun.enable = lib.mkForce false;

  # 2. Force la désactivation du conteneur OnlyOffice via son service systemd
  systemd.services.docker-onlyoffice-docs.enable = lib.mkForce false;

  # 3. Force la désactivation d'Open WebUI pour contourner l'échec de build
  services.open-webui.enable = lib.mkForce false;

  # 4. Ajout d'outils système indispensables pour le diagnostic dans ton terminal
  environment.systemPackages = with pkgs; [
    pciutils    # lspci
    usbutils    # lsusb
    htop        # surveillance CPU/RAM
    iotop       # surveillance disques
  ];
}
