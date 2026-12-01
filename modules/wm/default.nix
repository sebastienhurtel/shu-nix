{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.shu.wm;
in
{
  imports = [
    ./dm.nix
    ./gnome.nix
    ./hyprland
    ./stylix.nix
  ];
  options.shu.wm = with lib; {
    enable = mkEnableOption "Enable window manager.";
    manager = mkOption {
      type = types.str;
      default = "gnome";
    };
  };
  config = lib.mkIf cfg.enable {
    networking.networkmanager = {
      enable = true;
      plugins = [ pkgs.networkmanager-strongswan ];
    };
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services = {
      logind.settings.Login.HandlePowerKey = "suspend";
      upower.enable = true;
      gnome = {
        gcr-ssh-agent.enable = true;
        evolution-data-server.enable = true;
      };
    };
    shu = {
      gtk.enable = true;
      hypridle.enable = true;
      home = {
        noctalia.enable = true;
      };
    };

    shu.dm = {
      enable = true;
      manager = if cfg.manager == "gnome" then "gdm" else "noctalia-greeter";
    };
    shu.gnome.enable = cfg.manager == "gnome";
    shu.hyprland.enable = cfg.manager == "hyprland";
    shu.stylix.enable = cfg.manager != "headless";
  };
}
