# actualbudget config

{ config, lib, hosts, private, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.actualbudget;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types elem;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.actualbudget = {
    enable = mkEnableOption "Enable actualbudget";

    nodes = {
      service = mkOption {
        type = types.listOf types.str;
        default = [ "inspirion" ];
      };

      storage = mkOption {
        type = types.listOf types.str;
        default = [ "linc-n2" ];
      };

      backup = mkOption {
        type = types.listOf types.str;
        default = [ "helix-b" ];
      };
    };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

  ##############################################################################
  # SERVICE
  ##############################################################################

    services.actual = mkIf (elem name cfg.nodes.service) {
      enable = true;
      openFirewall = true;
      settings = {
        port = 5006;
        hostname = "0.0.0.0";
      };
    };

  ##############################################################################
  # NGINX
  ##############################################################################

    services.nginx = mkIf (elem name cfg.nodes.service) {
      enable = mkDefault true;
      virtualHosts = {
        "actual.${private.domains.home}" = {
          forceSSL = true;
          useACMEHost = "${private.domains.home}";
          locations."/".proxyPass = "http://127.0.0.1:5006";
        };
      };
    };

  ##############################################################################
  # SUBVOLUMES
  ##############################################################################

    marci.subvolumes.paths = mkIf (elem name cfg.nodes.service) {
      "/var/lib/private/actual" = {
        requiredBy = [ "actual.service" ];
      };
    };

  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # BTRFS
  ##############################################################################

    marci.services.btrbk = {
      enable = true;

      instances.btrbk.settings = mkIf (elem name cfg.nodes.service) {
        volume."/".subvolume = {
          "${service-dir}/private/actual" = {
            snapshot_create = "always";
            snapshot_dir = "/${snapshot-dir}/private/actual";
            target = "ssh://${hosts.${builtins.head cfg.nodes.backup}.tailscale-ip}/${backup-dir}/${name}/private/actual";
          };
        };
      };

  ##############################################################################
  # BTRFS ON TARGET
  ##############################################################################

      target = mkIf (elem name cfg.nodes.backup) true;
    };

  };
}
