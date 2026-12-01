{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.shu.dm;
  hyprland = config.programs.hyprland.package;
  clamshell = lib.getExe pkgs.clamshell;
  monitorRules =
    config.home-manager.users.${username}.wayland.windowManager.hyprland.settings.monitor;
  greeterConfig = pkgs.writeText "greetd-hyprland.conf" ''
    ${lib.concatMapStrings (rule: "monitor = ${rule}\n") monitorRules}
    bindl = , switch:off:Lid Switch, exec, ${clamshell} open
    bindl = , switch:on:Lid Switch, exec, ${clamshell} closed
    exec-once = ${clamshell}
    exec-once = ${lib.getExe config.programs.regreet.package}; ${lib.getExe' hyprland "hyprctl"} dispatch exit
    misc {
      disable_hyprland_logo = true
      disable_splash_rendering = true
    }
  '';

  dmConfigs = {
    gdm = {
      xserver = {
        enable = true;
        displayManager.gdm = {
          enable = true;
          wayland = true;
        };
      };
    };

    greetd = {
      enable = true;
      restart = true;
      greeterManagesPlymouth = true;
      settings.default_session.command = lib.mkIf config.shu.hyprland.enable "${pkgs.dbus}/bin/dbus-run-session ${hyprland}/bin/start-hyprland -- --config ${greeterConfig}";
    };

    noctalia-greeter = {
      enable = true;
    };
  };
in
{
  options.shu.dm = {
    enable = lib.mkEnableOption "Enable shu dm";
    manager =
      with lib;
      mkOption {
        type = types.enum [
          "greetd"
          "gdm"
          "noctalia-greeter"
        ];
        default = "gdm";
      };
  };
  config = lib.mkIf cfg.enable {
    services.displayManager.${cfg.manager} = dmConfigs.${cfg.manager};
    security.pam.services.greetd.fprintAuth = false;
  };
}
