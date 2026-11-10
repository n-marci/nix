{ config, lib, pkgs, ... }:

let
  inherit (config.marci.host) user;
  cfg = config.marci.programs.vscodium;
  inherit (lib) mkEnableOption mkIf;
in
{
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.programs.vscodium = {
    enable = mkEnableOption "Enable configuration for the vscodium program";
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {
    home-manager.users.${user} = {
      programs = {
        vscodium = {
          enable = true;
          package = pkgs.vscodium.fhsWithPackages (ps: with ps; [ python3Minimal libusb1 ]);
        };
      };
    };
  };
}
