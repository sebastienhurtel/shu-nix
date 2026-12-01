{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  cfg = config.shu.hyprland;
  noctaliaShell = "${config.home-manager.users.${username}.programs.noctalia.package}/bin/noctalia";

  # Lua helpers
  # `lua` marks a string as raw Lua (rendered as-is, not quoted)
  lua = lib.generators.mkLuaInline;
  toLua = lib.generators.toLua { };
  # dispatcher that runs a shell command
  exec = cmd: "hl.dsp.exec_cmd(${toLua cmd})";
  # one `hl.bind(keys, dispatcher[, opts])` call
  mkBind = keys: dispatcher: { _args = [ keys (lua dispatcher) ]; };
  mkBindLocked = keys: dispatcher: {
    _args = [
      keys
      (lua dispatcher)
      { locked = true; }
    ];
  };

  mod = "SUPER";

  toggleAnimationsScript = pkgs.writeShellScriptBin "toggleAnimations" ''
    ${noctaliaShell} msg call powerProfile toggleNoctaliaPerformance;
    HYPRGAMEMODE=$(${pkgs.hyprland}/bin/hyprctl getoption animations:enabled | awk 'NR==1{print $2}')
    if [ "$HYPRGAMEMODE" = 1 ] || [ "$HYPRGAMEMODE" = true ] ; then
        ${pkgs.hyprland}/bin/hyprctl eval 'hl.config({
            animations = { enabled = false },
            decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0 },
            general = { gaps_in = 0, gaps_out = 0, border_size = 1 },
        })'
        exit
    fi
    ${pkgs.hyprland}/bin/hyprctl reload
  '';

  toggleAnimations = lib.getExe toggleAnimationsScript;

  yazi = "${pkgs.kitty}/bin/kitty --class yazi ${pkgs.yazi}/bin/yazi";

  screenshot =
    target:
    "${pkgs.grimblast}/bin/grimblast --notify copysave ${target} /home/${username}/Pictures/Screenshots/$(${pkgs.coreutils}/bin/coreutils --coreutils-prog=date --iso-8601=seconds).png";

  windowrule = [
    {
      name = "yazi";
      match = {
        class = "^(yazi)$";
      };
      animation = "popin";
      float = true;
    }
    {
      name = "nm-connection-editor";
      match = {
        class = "^(nm-connection-editor)$";
      };
      float = true;
    }
    {
      name = "pwvucontrol";
      match = {
        class = "^(pwvucontrol)$";
      };
      float = true;
    }
    {
      name = "nautilus";
      match = {
        class = "^(org.gnome.Nautilus)$";
      };
      float = true;
    }
    {
      name = "xdg-desktop-portal-gtk";
      match = {
        class = "^(xdg-desktop-portal-gtk)$";
      };
      float = true;
    }
  ];

  binds = {
    bind = [
      (mkBind "${mod} + E" (exec "${noctaliaShell} msg panel-toggle launcher"))
      (mkBind "${mod} + ESCAPE" (exec "${noctaliaShell} msg session lock"))
      (mkBind "${mod} + Q" "hl.dsp.window.close()")
      (mkBind "${mod} + SHIFT + F" "hl.dsp.window.float({ action = \"toggle\" })")
      (mkBind "${mod} + up" "hl.dsp.window.fullscreen({ mode = \"maximized\" })")
      (mkBind "${mod} + SHIFT + up" "hl.dsp.window.fullscreen({ mode = \"fullscreen\" })")
      (mkBind "${mod} + O" "hl.dsp.layout(\"rollprev\")")
      (mkBind "${mod} + SHIFT + O" "hl.dsp.layout(\"rollnext\")")
      (mkBind "${mod} + h" "hl.dsp.focus({ direction = \"left\" })")
      (mkBind "${mod} + l" "hl.dsp.focus({ direction = \"right\" })")
      (mkBind "${mod} + k" "hl.dsp.focus({ direction = \"up\" })")
      (mkBind "${mod} + j" "hl.dsp.focus({ direction = \"down\" })")
      (mkBind "${mod} + SHIFT + h" "hl.dsp.window.move({ direction = \"left\" })")
      (mkBind "${mod} + SHIFT + l" "hl.dsp.window.move({ direction = \"right\" })")
      (mkBind "${mod} + SHIFT + k" "hl.dsp.window.move({ direction = \"up\" })")
      (mkBind "${mod} + SHIFT + j" "hl.dsp.window.move({ direction = \"down\" })")
      (mkBind "${mod} + G" "hl.dsp.group.toggle()")
      (mkBind "${mod} + bracketleft" "hl.dsp.group.prev()")
      (mkBind "${mod} + bracketright" "hl.dsp.group.next()")
      (mkBind "CTRL + SHIFT + h" "hl.dsp.window.move({ direction = \"left\", group_aware = true })")
      (mkBind "CTRL + SHIFT + l" "hl.dsp.window.move({ direction = \"right\", group_aware = true })")
      (mkBind "CTRL + SHIFT + k" "hl.dsp.window.move({ direction = \"up\", group_aware = true })")
      (mkBind "CTRL + SHIFT + j" "hl.dsp.window.move({ direction = \"down\", group_aware = true })")
      (mkBind "${mod} + page_up" "hl.dsp.focus({ workspace = \"-1\" })")
      (mkBind "${mod} + page_down" "hl.dsp.focus({ workspace = \"+1\" })")
      (mkBind "${mod} + N" (exec "${noctaliaShell} msg panel-toggle control-center notifications"))
      (mkBind "Print" (exec (screenshot "area")))
      (mkBind "SHIFT + Print" (exec (screenshot "output")))
      (mkBind "${mod} + A" (exec toggleAnimations))
      (mkBind "${mod} + F" (
        exec "hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"${yazi}\")' || ${yazi}"
      ))
    ]
    ++ binds.workspaces;

    bindl = [
      (mkBindLocked "XF86AudioRaiseVolume" (exec "${noctaliaShell} msg volume-up"))
      (mkBindLocked "XF86AudioLowerVolume" (exec "${noctaliaShell} msg volume-down"))
      (mkBindLocked "XF86AudioMute" (exec "${noctaliaShell} msg volume-mute"))
      (mkBindLocked "XF86AudioMicMute" (exec "${noctaliaShell} msg mic-mute"))
      (mkBindLocked "XF86AudioPlay" (exec "${noctaliaShell} msg media toggle"))
      (mkBindLocked "XF86AudioNext" (exec "${noctaliaShell} msg media next"))
      (mkBindLocked "XF86AudioPrev" (exec "${noctaliaShell} msg media previous"))
      (mkBindLocked "switch:off:Lid Switch" (exec "${lib.getExe pkgs.clamshell} open"))
      (mkBindLocked "switch:on:Lid Switch" (exec "${lib.getExe pkgs.clamshell} closed"))
      (mkBindLocked "XF86MonBrightnessUp" (exec "${noctaliaShell} msg brightness-up"))
      (mkBindLocked "XF86MonBrightnessDown" (exec "${noctaliaShell} msg brightness-down"))
    ];

    workspaces = (
      # workspaces
      # binds $mod + [shift +] {1..9} to [move to] workspace {1..9}
      builtins.concatLists (
        builtins.genList (
          i:
          let
            ws = i + 1;
          in
          [
            (mkBind "${mod} + code:1${toString i}" "hl.dsp.focus({ workspace = ${toString ws} })")
            (mkBind "${mod} + SHIFT + code:1${toString i}" "hl.dsp.window.move({ workspace = ${toString ws} })")
          ]
        ) 9
      )
    );
  };

  gestures = [
    {
      fingers = 3;
      direction = "horizontal";
      action = "workspace";
    }
  ];

  exec-once = [
    "uwsm app -- ${lib.getExe pkgs.clamshell-listener}"
    "uwsm app -- ${pkgs.emacs-pgtk}/bin/emacsclient -c"
    "uwsm app -- ${pkgs.alacritty}/bin/alacritty -e zsh -c 'tmux new-session -A -s 0'"
    "uwsm app -- ${pkgs.alacritty}/bin/alacritty -e zsh -c 'tmux new-session -A -s 1'"
    "uwsm app -- ${pkgs.google-chrome}/bin/google-chrome-stable"
  ];

in
{
  options.shu.hyprland.enable = lib.mkEnableOption "Enable shuHyprland";
  config = lib.mkIf cfg.enable {
    programs = {
      uwsm.package = pkgs.uwsm;
      hyprland = {
        enable = true;
        withUWSM = true;
      };
      seahorse.enable = true;
    };
    networking.networkmanager = {
      enable = true;
      plugins = [ pkgs.networkmanager-strongswan ];
    };
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services = {
      displayManager.noctalia-greeter.enable = true;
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

    home-manager.users.${username} = {
      services = {
        copyq.enable = false;
        hyprpaper.enable = true;
        hyprpolkitagent.enable = true;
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
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        # conflict with UWSM
        systemd.enable = false;
        # each attribute renders as `hl.<name>(...)`, lists as one call per element
        settings = {
          window_rule = windowrule;
          on = {
            _args = [
              "hyprland.start"
              (lua ''
                function()
                ${lib.concatMapStrings (cmd: "  hl.exec_cmd(${toLua cmd})\n") exec-once}end'')
            ];
          };
          # top-level call: runs on every (re)load: login, `hyprctl reload`, HM activation
          exec_cmd = lib.getExe pkgs.clamshell;
          # Lua has no `bindl`: locked binds are `hl.bind` with `{ locked = true }`
          bind = binds.bind ++ binds.bindl;
          monitor = [
            {
              output = "eDP-1";
              mode = "1920x1200@60";
              position = "0x0";
              scale = 1;
            }
            # any external monitor: highest refresh rate (Samsung → 2560x1440@144)
            {
              output = "";
              mode = "highrr";
              position = "auto-left";
              scale = 1;
            }
            #prevent hyprlock from crashing
            # https://github.com/hyprwm/hyprlock/issues/434
            {
              output = "FALLBACK";
              mode = "1920x1080@60";
              position = "auto";
              scale = 1;
            }
          ];

          gesture = gestures;

          curve = {
            _args = [
              "myBezier"
              {
                type = "bezier";
                points = [
                  [
                    0.02
                    0.7
                  ]
                  [
                    0.1
                    1.02
                  ]
                ];
              }
            ];
          };

          animation = [
            {
              leaf = "windows";
              enabled = true;
              speed = 7;
              bezier = "myBezier";
            }
            {
              leaf = "windowsOut";
              enabled = true;
              speed = 7;
              bezier = "default";
              style = "popin 80%";
            }
            {
              leaf = "border";
              enabled = true;
              speed = 7;
              bezier = "default";
            }
            {
              leaf = "borderangle";
              enabled = true;
              speed = 8;
              bezier = "default";
            }
            {
              leaf = "fade";
              enabled = true;
              speed = 5;
              bezier = "default";
            }
            {
              leaf = "workspaces";
              enabled = true;
              speed = 5;
              bezier = "default";
              style = "slide";
            }
            {
              leaf = "layersIn";
              enabled = true;
              speed = 4;
              bezier = "default";
            }
          ];

          # options: rendered as a single `hl.config({ ... })`
          config = {
            input = {
              kb_layout = "us_qwerty-fr";
            };
            general = {
              gaps_in = 5;
              gaps_out = {
                top = 1;
                right = 8;
                bottom = 8;
                left = 8;
              };
              border_size = 2;
              resize_on_border = true;
              allow_tearing = false;
              layout = "master";
            };

            misc = {
              always_follow_on_dnd = true;
              animate_manual_resizes = false;
              disable_autoreload = true;
              disable_hyprland_logo = true;
              focus_on_activate = true;
              layers_hog_keyboard_focus = true;
              middle_click_paste = false;
            };

            master = {
              special_scale_factor = 1.0;
              mfact = 0.54;
            };

            decoration = {
              rounding = 6;
              active_opacity = 0.99;
              inactive_opacity = 0.89;
              fullscreen_opacity = 1.0;

              shadow = {
                enabled = true;
                range = 4;
                render_power = 3;
              };

              blur = {
                enabled = true;
                size = 2;
                passes = 2;
                brightness = 1;
                contrast = 1.4;
                ignore_opacity = true;
                noise = 0;
                new_optimizations = true;
                xray = true;
              };
            };

            animations = {
              enabled = true;
            };
          };
        };
      };
    };
  };
}
