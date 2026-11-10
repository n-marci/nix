# orchestration across hosts - imported into every host by mkHost
# each block filters by config.marci.host.name which role it plays on this host

{ lib, ... }:

let
  inherit (lib) mkOption types;
in
{
  imports = [
    ./services.nix
  ];

  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.mesh = {
    enable = mkOption {
      type = types.bool;
      default = true;
      description = "take part in the mesh (disabled for install configurations)";
    };
  };
}
