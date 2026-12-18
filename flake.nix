{
  description = "Shu's configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    # noctalia = {
    #   url = "github:noctalia-dev/noctalia";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    nix-bwrapper.url = "github:Naxdy/nix-bwrapper";

    nixvirt = {
      # FlakeHub serves tagged releases; GitHub master is frequently broken
      url = "https://flakehub.com/f/AshleyYakeley/NixVirt/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  outputs =
    inputs:
    with inputs;
    let
      nixpkgsWithOverlays = {
        config.allowUnfree = true;
        overlays = [
          (import ./overlays inputs)
          nix-bwrapper.overlays.default
        ];
      };

      configurationDefaults = args: {
        nixpkgs = nixpkgsWithOverlays;
        home-manager = {
          extraSpecialArgs = args;
          useGlobalPkgs = true;
          useUserPackages = true;
        };
      };

      argDefaults = {
        inherit
          self
          agenix
          disko
          nix-index-database
          nixos-hardware
          stylix
          noctalia
          nixvirt
          ;
      };

      mkNixosConfiguration =
        {
          hostname,
          username,
          wm ? "headless",
          args ? { },
        }:
        let
          specialArgs = argDefaults // args // { inherit hostname username wm; };
        in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            (configurationDefaults specialArgs)
            home-manager.nixosModules.home-manager
            ./modules
            ./hosts/${hostname}
          ];
        };
    in
    {
      nixosConfigurations.squarepusher = mkNixosConfiguration {
        hostname = "squarepusher";
        username = "sebastien";
        wm = "hyprland";
      };
      nixosConfigurations.marcus = mkNixosConfiguration {
        hostname = "marcus";
        username = "sebastien";
        wm = "hyprland";
      };
      nixosConfigurations.deftones = mkNixosConfiguration {
        hostname = "deftones";
        username = "sebastien";
      };
      nixosConfigurations.aphex = mkNixosConfiguration {
        hostname = "aphex";
        username = "sebastien";
      };
    };
}
