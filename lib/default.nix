# helper functions to build the mesh out of hosts/, blocks/ and mesh/

{ inputs }:

let
  inherit (inputs.nixpkgs) lib;
  inherit (lib) mapAttrs filterAttrs;
in
rec {

  ##############################################################################
  # READ HOSTS
  ##############################################################################

  # every directory in `dir` is a nixos host described by its meta.nix
  readHosts = { dir, private }:
    mapAttrs (name: _: import (dir + "/${name}/meta.nix") { inherit private; })
      (filterAttrs (_: type: type == "directory") (builtins.readDir dir));

  ##############################################################################
  # MKHOST
  ##############################################################################

  # colmena node module for a single host
  mkHost = { name, meta, dir }: {
    imports = [
      ../blocks
      ../mesh
      (dir + "/${name}/configuration.nix")
    ];

    marci.host = { inherit name; } // removeAttrs meta [ "deployment" ];

    deployment = (meta.deployment or { }) // {
      tags = meta.tags or [ ];
    };
  };

  ##############################################################################
  # MKMESH
  ##############################################################################

  # builds the colmena hive and the install configurations for all hosts
  #   colmena apply                                  -> regular deployment
  #   nixosConfigurations.<host> (e.g. nixos-anywhere) -> first installation
  mkMesh = { dir, otherHosts, private, nixpkgs, specialArgs ? { } }:
    let
      nixosHosts = readHosts { inherit dir private; };

      colmena = {
        meta = {
          inherit nixpkgs;
          specialArgs = specialArgs // {
            inherit private;
            hosts = otherHosts // nixosHosts; # facts about every device, used by the mesh
          };
        };
      } // mapAttrs (name: meta: mkHost { inherit name meta dir; }) nixosHosts;

      colmenaHive = inputs.colmena.lib.makeHive colmena;
    in
    {
      inherit colmena colmenaHive;

      # same configuration as deployed by colmena, but with the install profile
      nixosConfigurations = mapAttrs (_: node: node.extendModules {
        modules = [ { marci.profiles.install.enable = true; } ];
      }) colmenaHive.nodes;
    };
}
