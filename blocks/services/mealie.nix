# mealie config

{ config, lib, hosts, private, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.mealie;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.mealie = {
    enable = mkEnableOption "Enable mealie";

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

    services.mealie = {
      enable = true;
      port = 9925;
      listenAddress = "0.0.0.0";
      settings = {
        BASE_URL = "https://mealie.${private.domains.home}";
      };
    };

    # for now i needed to specifiy the mealie user myself, since the module did not do it apparently
    users.users.mealie = {
      name = "mealie";
      group = "mealie";
      isSystemUser = true;
    };
    users.groups.mealie = { };

  ##############################################################################
  # NGINX
  ##############################################################################

    services.nginx = {
      enable = mkDefault true;
      virtualHosts = {
        "mealie.${private.domains.home}" = {
          forceSSL = true;
          useACMEHost = "${private.domains.home}";
          locations."/".proxyPass = "http://127.0.0.1:9925";
        };
      };
    };

  ##############################################################################
  # SUBVOLUMES
  ##############################################################################

    marci.subvolumes.paths."/var/lib/private/mealie" = {
      requiredBy = [ "mealie.service" ];
    };

  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # BTRFS
  ##############################################################################

    services.btrbk.instances.btrbk.settings.volume."/".subvolume = mkIf (cfg.backup) {
      "${service-dir}/private/mealie" = {
        snapshot_create = "always";
        snapshot_dir = "/${snapshot-dir}/private/mealie";
        target = "ssh://${hosts.${cfg.backupTarget}.tailscale-ip}/${backup-dir}/${name}/private/mealie";
      };
    };
  };
}
