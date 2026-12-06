{
  lib,
  pkgs,
  modulesPath,
  nixos-hardware,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    "${nixos-hardware}/lenovo/thinkpad/z/gen2"
  ];
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    initrd = {
      luks.devices.luksroot.device = "/dev/disk/by-uuid/46e63b6c-fcb1-49e9-b5e8-e865d1a300b0";
      kernelModules = [ "dm-snapshot" ];
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "thunderbolt" # test: external screen via TB dock at LUKS prompt (systemd stage 1)
        "usb_storage"
        "sd_mod"
        "rtsx_pci_sdmmc"
      ];
    };
    kernelModules = [ "kvm-amd" ];
    extraModulePackages = [ ];
    kernelPackages = pkgs.linuxPackages_latest;
  };
  hardware = {
    sane = {
      enable = true;
      openFirewall = true;
      extraBackends = [ pkgs.sane-airscan ];
      brscan4 = {
        enable = true;
        netDevices = {
          home = {
            model = "DCP-9020CDW";
            ip = "192.168.1.7";
          };
        };
      };
    };
  };

  systemd.services.cs35l41-resume-fix = {
    description = "Rebind CS35L41 speaker amp after resume";
    wantedBy = [
      "suspend.target"
      "hibernate.target"
      "hybrid-sleep.target"
      "suspend-then-hibernate.target"
    ];
    after = [
      "suspend.target"
      "hibernate.target"
      "hybrid-sleep.target"
      "suspend-then-hibernate.target"
    ];
    serviceConfig.Type = "oneshot";
    script = ''
      drv=/sys/bus/i2c/drivers/cs35l41-hda
      for amp in i2c-CSC3551:00-cs35l41-hda.0 i2c-CSC3551:00-cs35l41-hda.1; do
        if [ -e "$drv/$amp" ]; then echo "$amp" > "$drv/unbind"; fi
      done
      sleep 1
      for amp in i2c-CSC3551:00-cs35l41-hda.0 i2c-CSC3551:00-cs35l41-hda.1; do
        echo "$amp" > "$drv/bind"
      done
    '';
  };

  fileSystems = {
    "/" = {
      device = "/dev/mapper/vgnixos-root";
      fsType = "ext4";
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/5503-6B09";
      fsType = "vfat";
    };
    "/nix" = {
      device = "/dev/mapper/vgnixos-nix";
      fsType = "ext4";
      options = [ "noatime" ];
    };
    "/home" = {
      device = "/dev/mapper/vgnixos-home";
      fsType = "ext4";
    };
    "/tmp" = {
      device = "/dev/mapper/vgnixos-tmp";
      fsType = "ext4";
    };
    "/var" = {
      device = "/dev/mapper/vgnixos-var";
      fsType = "ext4";
    };
  };

  # Keyboardio
  services = {
    udev = {
      packages = [ pkgs.sane-airscan ];
      extraRules = ''
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="1209", ATTRS{idProduct}=="2301", SYMLINK+="Model01",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="1209", ATTRS{idProduct}=="2300", SYMLINK+="Model01",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="3496", ATTRS{idProduct}=="0006", SYMLINK+="Model100",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="3496", ATTRS{idProduct}=="0005", SYMLINK+="Model100",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="3496", ATTRS{idProduct}=="00a1", SYMLINK+="Preonic",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="3496", ATTRS{idProduct}=="00a3", SYMLINK+="Preonic",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="3496", ATTRS{idProduct}=="00a0", SYMLINK+="Preonic",  ENV{ID_MM_DEVICE_IGNORE}="1", ENV{ID_MM_CANDIDATE}="0", TAG+="uaccess", TAG+="seat"
      '';
    };
    hardware.bolt.enable = true;
  };

  swapDevices = [ ];
  zramSwap.enable = true;
  networking.useDHCP = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  system.stateVersion = "23.11";
}
