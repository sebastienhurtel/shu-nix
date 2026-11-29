pkgs: {
  pyang = pkgs.callPackage ./pyang.nix { };
  libnetconf2 = pkgs.callPackage ./libnetconf2.nix { };
  sysrepo = pkgs.callPackage ./sysrepo.nix { };
  netopeer2 = pkgs.callPackage ./netopeer2.nix { };
  libyang-cpp = pkgs.callPackage ./libyang-cpp.nix { };
  netconf-cli = pkgs.callPackage ./netconf-cli.nix { };

  clamshell = pkgs.writeShellApplication {
    name = "clamshell";
    runtimeInputs = with pkgs; [
      hyprland
      jq
      gnugrep
    ];
    text = builtins.readFile ./clamshell/clamshell.sh;
  };
  clamshell-listener = pkgs.writeShellApplication {
    name = "clamshell-listener";
    runtimeInputs = with pkgs; [
      socat
      clamshell
    ];
    text = builtins.readFile ./clamshell/clamshell-listener.sh;
  };
}
