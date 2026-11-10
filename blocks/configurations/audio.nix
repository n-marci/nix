# audio config

{ config, lib, pkgs, ... }:

let
  cfg = config.marci.configurations.audio;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.configurations.audio= {
    enable = mkEnableOption "Enable audio";
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {
    security.rtkit.enable = true;
    # services.pulseaudio.enable = false;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      jack.enable = true;
    };

    environment.systemPackages = with pkgs; [
      pulseaudio # just to have the command line tools available
    ];

  };
}
