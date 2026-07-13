{ config, lib, pkgs, modulesPath, ... }:

{
  # Importe les pilotes de base nécessaires au scan du matériel
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ]; # À remplacer par "kvm-amd" si tu as un processeur AMD
  boot.extraModulePackages = [ ];

  # =========================================================================
  # MAPPAGE DES PARTITIONS (À adapter UNE SEULE FOIS avec tes vrais UUID)
  # =========================================================================

  # 1. La partition EFI (Partagée ou dédiée à NixOS)
  fileSystems."/boot" = {
    # Remplacer par l'UUID de ta partition de BOOT (ex: "1234-ABCD")
    device = "/dev/disk/by-uuid/CHANGEME_UUID_BOOT";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  # 2. La partition Système Racine de NixOS
  fileSystems."/" = {
    # Remplacer par l'UUID de ta partition Linux NixOS
    device = "/dev/disk/by-uuid/CHANGEME_UUID_ROOT";
    fsType = "ext4";
  };

  # 3. Partition de Swap (Optionnelle, recommandée si tu as un dual-boot)
  swapDevices = [
    # { device = "/dev/disk/by-uuid/CHANGEME_UUID_SWAP"; }
  ];

  # =========================================================================
  # OPTIONNEL : Accéder à tes partitions Windows ou Data Linux depuis NixOS
  # =========================================================================
  # Si tu veux voir ton disque Windows (NTFS) directement dans ton explorateur :
  # fileSystems."/mnt/windows" = {
  #   device = "/dev/disk/by-uuid/CHANGEME_UUID_WINDOWS_NTFS";
  #   fsType = "ntfs3";
  #   options = [ "rw" "uid=1000" ];
  # };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
