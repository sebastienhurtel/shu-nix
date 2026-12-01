{
  config,
  lib,
  pkgs,
  username,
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

    programs.seahorse.enable = true;

    shu = {
      gtk.enable = true;
      hypridle.enable = true;
      home.noctalia.enable = true;
      dm = {
        enable = true;
        manager = if cfg.manager == "gnome" then "gdm" else "noctalia-greeter";
      };
      gnome.enable = cfg.manager == "gnome";
      hyprland.enable = cfg.manager == "hyprland";
      stylix.enable = cfg.manager != "headless";
    };

    home-manager.users.${username} = {
      services = {
        network-manager-applet.enable = true;
        udiskie.enable = true;
      };
      home = {
        packages = with pkgs; [
          brightnessctl
          fira
          font-awesome
          geist-font
          grimblast
          jetbrains-mono
          nautilus
          nerd-fonts.jetbrains-mono
          papirus-icon-theme
          playerctl
        ];
        sessionVariables.NIXOS_OZONE_WL = "1";
      };
    };
  };
}
