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
  monitorRules = config.home-manager.users.${username}.wayland.windowManager.hyprland.settings.monitor;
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
      libinput.enable = true;
      xserver = {
        enable = true;
        displayManager.gdm = {
          enable = true;
          wayland = true;
        };
      };
      dbus.enable = true;
    };

    greetd = {
      libinput.enable = true;
      greetd = {
        enable = true;
        restart = true;
        greeterManagesPlymouth = true;
        settings.default_session.command = lib.mkIf config.shu.hyprland.enable "${pkgs.dbus}/bin/dbus-run-session ${hyprland}/bin/start-hyprland -- --config ${greeterConfig}";
      };
    };
  };
in
{
  options.shu.dm = {
    enable = lib.mkEnableOption "Enable shu dm";
    dm =
      with lib;
      mkOption {
        type = types.enum [
          "greetd"
          "gdm"
        ];
        default = "gdm";
      };
  };
  config = lib.mkIf cfg.enable {
    services = dmConfigs.${cfg.dm};
    programs.regreet.enable = cfg.dm == "greetd";
    security.pam.services.greetd.fprintAuth = lib.mkIf (cfg.dm == "greetd") false;
  };
}
