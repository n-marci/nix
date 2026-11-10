# audiobookshelf config

{ config, lib, hosts, private, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.audiobookshelf;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.audiobookshelf = {
    enable = mkEnableOption "Enable audiobookshelf";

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

    services.audiobookshelf = {
      enable = true;
      port = 8000; # default port is 8000
      openFirewall = true;
      host = "0.0.0.0";
    };

  ##############################################################################
  # NGINX
  ##############################################################################

    services.nginx = {
      enable = mkDefault true;
      virtualHosts = {
        "audiobookshelf.${private.domains.home}" = {
          forceSSL = true;
          useACMEHost = "${private.domains.home}";
          locations."/" = {
            proxyPass = "http://127.0.0.1:8000";
            proxyWebsockets = true;
          };
        };
      };
    };

  ##############################################################################
  # SUBVOLUMES
  ##############################################################################

    marci.subvolumes.paths."/var/lib/audiobookshelf" = {
      requiredBy = [ "audiobookshelf.service" ];
    };

  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # BTRFS
  ##############################################################################

    services.btrbk.instances.btrbk.settings.volume."/".subvolume = mkIf (cfg.backup) {
      "${service-dir}/audiobookshelf" = {
        snapshot_create = "always";
        snapshot_dir = "/${snapshot-dir}/audiobookshelf";
        target = "ssh://${hosts.${cfg.backupTarget}.tailscale-ip}/${backup-dir}/${name}/audiobookshelf";
      };
    };
  };
}
