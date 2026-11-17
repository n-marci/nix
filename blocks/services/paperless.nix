# paperless config

{ config, lib, pkgs, inputs, hosts, private, ... }:

let
  paperless-pkgs = import inputs.nixpkgs-paperless { inherit (pkgs.stdenv.hostPlatform) system; };
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.paperless;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.paperless = {
    enable = mkEnableOption "Enable paperless";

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

    services.paperless = {
      enable = true;
      # TODO: drop the pin (and the flake input) once nixpkgs' paperless-ngx accepts its torch version (3.4.2 needs torch >=2.13,<2.15)
      package = paperless-pkgs.paperless-ngx;
      port = 28981;
      address = "0.0.0.0"; # default is localhost - 0.0.0.0 makes the instance available in the whole network
      settings = {
        PAPERLESS_OCR_LANGUAGE = "deu+eng";
        PAPERLESS_ADMIN_USER = "caesar";
        # PAPERLESS_DEBUG = "true";
        PAPERLESS_URL = "https://paperless.${private.domains.home}";
      };
      passwordFile = config.sops.secrets.paperless-pass.path;

      # database.createLocally = true; # creates postgresql database - maybe transition at some point
    };

  ##############################################################################
  # SAMBA
  ##############################################################################

    # NON DECLARITIVE SETUP : run 'sudo smbpasswd -a paperless-consume' once
    
    services.samba = {
      enable = true;
      openFirewall = true;
      settings = {
        global = {
          "invalid users" = [
            "root"
          ];
          "passwd program" = "/run/wrappers/bin/passwd %u";
          security = "user";
        };

        paperless-consume = {
          path = "/var/lib/paperless/consume";
          "valid users" = "paperless-consume";
          "create mask" = "0664";
          "directory mask" = "2775";
          browseable = "yes";
          "guest ok" = "no";
          "read only" = "no";
          comment = "private samba share for the paperless consume directory";
        };
      };
    };

    systemd.tmpfiles.rules = [ # had to set it manually in existing setup - this should set it declaratively
      "d /var/lib/paperless/consume 2775 paperless paperless - -"
    ];

    # --- SAMBA USER ---

    users.users.paperless-consume = {
      name = "paperless-consume";
      group = "paperless-consume";
      extraGroups = [ "paperless" ];
      isSystemUser = true;
    };
    users.groups.paperless-consume = { };

  ##############################################################################
  # NGINX
  ##############################################################################

    services.nginx = {
      enable = mkDefault true;
      virtualHosts = {
        "paperless.${private.domains.home}" = {
          forceSSL = true;
          useACMEHost = "${private.domains.home}";
          locations."/".proxyPass = "http://127.0.0.1:28981";
        };
      };
    };

  ##############################################################################
  # SECRETS
  ##############################################################################

    sops.secrets.paperless-pass = { };

  ##############################################################################
  # SUBVOLUMES
  ##############################################################################

    marci.subvolumes.paths.${config.services.paperless.dataDir} = {
      requiredBy = map (s: "paperless-${s}.service") [ "secret-key" "scheduler" "task-queue" "consumer" "web" ];
    };

  ##############################################################################
  # POSTGRES DB EXPORT
  ##############################################################################

    # services.postgresqlBackup = mkIf (config.marci.services.paperless.backup) {
    #   enable = true;
    #   startAt = "*-*-* 03:05:00";
    #   location = "/${db-export-directory}";
    #   databases = [ "paperless" ];
    # };

  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # BTRFS
  ##############################################################################

    services.btrbk.instances.btrbk.settings.volume."/".subvolume = mkIf (cfg.backup) {
      "${service-dir}/paperless" = {
        snapshot_create = "always";
        snapshot_dir = "/${snapshot-dir}/paperless";
        target = "ssh://${hosts.${cfg.backupTarget}.tailscale-ip}/${backup-dir}/${name}/paperless";
      };
      # "${database-directory}" = {
      #   snapshot_create = "always";
      #   snapshot_dir = "/${snapshot-dir}/paperless";
      #   target = "ssh://${hosts.${cfg.backupTarget}.tailscale-ip}/${backup-dir}/${name}/paperless";
      # };
      # "${db-export-directory}" = {
      #   snapshot_create = "always";
      #   snapshot_dir = "/${snapshot-dir}/paperless";
      #   target = "ssh://${hosts.${cfg.backupTarget}.tailscale-ip}/${backup-dir}/${name}/paperless";
      # };
    };
  };
}
