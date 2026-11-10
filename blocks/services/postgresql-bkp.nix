# postgresql backup configuration

{ config, lib, pkgs, unstable, ... }:
with lib; {
  options = {
    marci.services.pg-bkp = {
      enable = mkOption {
        type = types.bool;
        default = false;
      };

      databases = mkOption {
        default = [];
        type = types.listOf types.str;
      };
    };
  };
  
  config = mkIf (config.marci.services.pg-bkp.enable) {

    services.postgresqlBackup = {
      enable = true;
      startAt = "*-*-* 04:05:00";
      location = "/var/bkp/pg-dump";
      databases = config.marci.services.pg-bkp.databases;
    };
  };
}
