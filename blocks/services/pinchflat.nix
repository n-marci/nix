# pinchflat config

{ config, lib, hosts, private, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.pinchflat;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.pinchflat = {
    enable = mkEnableOption "Enable pinchflat";

    backup = mkOption {
      type = types.bool;
      default = false;
    };

    backupTarget = mkOption {
      type = types.str;
      default = "helix-b";
    };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

  ##############################################################################
  # SERVICE
  ##############################################################################

  # placeholder

  ##############################################################################
  # NGINX
  ##############################################################################

  # placeholder

  ##############################################################################
  # BTRFS
  ##############################################################################

  # placeholder

  ##############################################################################
  # YOUTUBE CHANNEL
  ##############################################################################

    # 3blue1brown
    # RealLifeLore
    # Veratasium
    # PBS Space Time
    # Real Engineering
    # Kurzgesagt
    # ScienceClic English
    # Prof. Dr. Christian Rieck

    # Mental Outlaw
    # Brodie Robertson
    # ChrisAtMachine
    # BugsWriter
    # Wolfgangs Channel
    # Techlore
    # ServeTheHome
    # Buschfunkistan
    # The Linux experiment
    # PBS Eons
    # 100 Sekunden Physik
    # The Thought Emporium
    # TomSka
    # VSauce
    # TED
    # minutephysics
    # Journey to the Microcosmos
    # Academy of Ideas
    # Little Star (Clothes repair)
    # Optimum Tech
    # Drew Gooden
    # Techlinked

    # ExplosmEntertainment
    # Game Grumps
    # Smallant
    # DougDougW
    # Lets Game It Out
    # Wirtual / WirtualTV
    # SovietWomble
    # cubfan
    # xisumavoid
    # Overwatch League
  };
}
