# facts about the host being built - set by mkHost from hosts/<name>/meta.nix

{ lib, ... }:

let
  inherit (lib) mkOption types;
  inherit (types) str nullOr listOf;
in
{

  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.host = {
    name = mkOption {
      type = str;
      description = "hostname, equal to the folder name in hosts/";
    };

    user = mkOption {
      type = str;
      default = "marci";
      description = "main user of the host";
    };

    ip = mkOption {
      type = str;
      default = "dynamic";
      description = "static ip of the host or \"dynamic\"";
    };

    tailscale-ip = mkOption {
      type = nullOr str;
      default = null;
    };

    interface = mkOption {
      type = nullOr str;
      default = null;
      description = "network interface used for the static ip";
    };

    graphics = mkOption {
      type = nullOr str;
      default = null;
      description = "graphics hardware, e.g. \"intel\" or \"nvidia\"";
    };

    tags = mkOption {
      type = listOf str;
      default = [ ];
      description = "tags, also used as colmena deployment tags";
    };

    sync-id = mkOption {
      type = nullOr str;
      default = null;
      description = "syncthing device id";
    };

    public-key = mkOption {
      type = nullOr str;
      default = null;
      description = "public ssh key of the host";
    };

    age-key = mkOption {
      type = nullOr str;
      default = null;
      description = "public age key of the host, used for sops (.sops.yaml)";
    };

    # paths relative to / without leading slash
    dirs = {
      service = mkOption {
        type = str;
        default = "var/lib";
      };

      snapshot = mkOption {
        type = str;
        default = "var/lib/.snapshots";
      };

      backup = mkOption {
        type = str;
        default = "srv/backup";
      };
    };
  };
}
