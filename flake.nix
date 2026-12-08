  {

  ##############################################################################
  # DESCRIPTION
  ##############################################################################

  description = "Configuration for all my computing devices (I am missing the NixOS Phone still)";

  ##############################################################################
  # INPUTS
  ##############################################################################

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-23.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      # url = "github:nix-community/home-manager/release-23.11";
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # quickshell = {
    #   url = "git+https://git.outfoxxed.me/quickshell/quickshell";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    colmena.url = "github:nix-community/colmena";
    flatpaks.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  ##############################################################################
  # OUTPUTS
  ##############################################################################

  outputs = inputs @ { self, nixpkgs, nixpkgs-stable, nixpkgs-unstable, ... }:
    let
      stable = import nixpkgs-stable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      unstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      private = import ./private;
      marci = import ./lib { inherit inputs; };

      mesh = marci.mkMesh {
        dir = ./hosts;
        otherHosts = import ./hosts/others.nix { inherit private; };
        inherit private;
        nixpkgs = unstable;
        specialArgs = { inherit inputs stable unstable; };
      };
    in {
      inherit (mesh) colmena colmenaHive nixosConfigurations;

      # nix run .#add-host -- [--admin] <name> <installer-ip> [syncthing-role]
      packages.x86_64-linux.add-host = unstable.writeShellApplication {
        name = "add-host";
        runtimeInputs = with unstable; [ age gawk git gnused mkpasswd nixos-anywhere openssh sops syncthing ];
        text = builtins.readFile ./scripts/add-host.sh;
      };

      # nix run .#sops-config - writes .sops.yaml and re-keys secrets/
      packages.x86_64-linux.sops-config = unstable.writeShellApplication {
        name = "sops-config";
        runtimeInputs = with unstable; [ git gnugrep sops ];
        runtimeEnv.SOPS_CONFIG = unstable.writeText "sops.yaml" mesh.sopsConfig;
        text = builtins.readFile ./scripts/sops-config.sh;
      };
    };
}
