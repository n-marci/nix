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
    # paperless-ngx 3.4.2 needs torch >=2.13,<2.15; this rev has torch 2.14.1 (see blocks/services/paperless.nix)
    nixpkgs-paperless.url = "github:nixos/nixpkgs/d4f25a3e562008648d45bcf2d70bcc7422cad84e";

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
    };
}
