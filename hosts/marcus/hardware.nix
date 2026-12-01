{
  config,
  lib,
  pkgs,
  modulesPath,
  nixos-hardware,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    nixos-hardware.nixosModules.lenovo-thinkpad-t14-amd-gen3
  ];

  boot = {
    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "usb_storage"
        "usbhid"
        "sd_mod"
      ];
      kernelModules = [ "dm-snapshot" ];
      luks.devices.luksroot.device = "/dev/disk/by-uuid/3cdb419d-d809-4753-8048-76299c1b2bf0";
    };
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelModules = [ "kvm-amd" ];
    extraModulePackages = [ ];
    kernelPackages = pkgs.linuxPackages_latest;
  };

  fileSystems."/" = {
    device = "/dev/mapper/vg--fedora-root";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/AC01-EA64";
    fsType = "vfat";
    options = [
      "fmask=0022"
      "dmask=0022"
    ];
  };

  fileSystems."/nix" = {
    device = "/dev/mapper/vg--fedora-nix";
    fsType = "ext4";
  };

  fileSystems."/home" = {
    device = "/dev/mapper/vg--fedora-home";
    fsType = "ext4";
  };

  fileSystems."/tmp" = {
    device = "/dev/mapper/vg--fedora-tmp";
    fsType = "ext4";
  };

  fileSystems."/var" = {
    device = "/dev/mapper/vg--fedora-var";
    fsType = "ext4";
  };

  swapDevices = [ ];
  zramSwap.enable = true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  system.stateVersion = "26.05";
}
