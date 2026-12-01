{
  config,
  lib,
  pkgs,
  self,
  username,
  ...
}:
let
  cfg = config.shu.home.stylix;
in
{
  # Stylix is imported at system level, home-manager options are automagically detected
  options.shu.home.stylix.enable = lib.mkEnableOption "Enable shu home stylix";
  config = lib.mkIf cfg.enable {
    home-manager.users.${username} = {
      stylix = {
        enable = true;
        base16Scheme = "${self}/modules/home/stylix/doom-one.yaml";
        image = "${self}/wallpaper.png";
        polarity = "dark";
        opacity = {
          applications = 0.9;
          desktop = 0.5;
        };
        fonts = {
          monospace = {
            package = pkgs.meslo-lgs-nf;
            name = "MesloLGS NF";
          };
          sansSerif = {
            package = pkgs.cantarell-fonts;
            name = "Cantarell";
          };
          serif = {
            package = pkgs.dejavu_fonts;
            name = "DejaVu Serif";
          };
          sizes = {
            applications = 12;
            terminal = 10.5;
            desktop = 13;
            popups = 13;
          };
        };
        cursor = {
          name = "Vanilla-DMZ-AA";
          size = 24;
          package = pkgs.vanilla-dmz;
        };
        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          dark = "Papirus-Dark";
          light = "Papirus";
        };
        targets.emacs.enable = false;
        targets.noctalia.enable = false;
      };
    };
  };
}
