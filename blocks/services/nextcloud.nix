# nextcloud config

{ config, pkgs, lib, hosts, private, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.nextcloud;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault mkOverride mkForce types;
  database-directory = "var/lib/postgresql";
  db-export-directory = "var/lib/psql-export";
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.nextcloud = {
    enable = mkEnableOption "Enable nextcloud";

    host = mkOption {
      type = types.str;
      default = "inspirion";
    };

    backup = {
      enable = mkEnableOption "Enable backup for nextcloud data directory and database";

      target = mkOption {
        type = types.str;
        default = "helix-b";
      };
    };

    fail2ban = mkOption {
      type = types.bool;
      default = false;
    };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

  ##############################################################################
  # SERVICE
  ##############################################################################

    services.nextcloud = mkIf (name == cfg.host) {
      enable = true;
      hostName = "nextcloud.${private.domains.home}";
      # hostName = "192.168.66.21";
      package = pkgs.nextcloud35;
      configureRedis = true;
      database.createLocally = true;
      maxUploadSize = "16G";
      https = true;

      autoUpdateApps.enable = true;
      extraAppsEnable = true;
      extraApps = {
        inherit (config.services.nextcloud.package.packages.apps) calendar contacts mail notes tasks gpoddersync repod integration_paperless integration_deepl; # possible apps: https://github.com/NixOS/nixpkgs/blob/nixos-unstable/pkgs/servers/nextcloud/packages/nextcloud-apps.json

        # nextcloud tasks since the release was not updated
        # tasks = pkgs.fetchNextcloudApp {
        #   url = "https://github.com/nextcloud/tasks/releases/download/v0.17.0/tasks.tar.gz";
        #   sha256 = "sha256:877bbdc51df382e2af5565c0ec235275edac11dbe0b13d7c718007a7c74a3d28";
        #   license = "agpl3Plus";
        # };
      };

      config = {
        dbtype = "pgsql";
        # dbhost = "localhost";
        # adminuser = "caesar";
        # adminpassFile = config.sops.secrets.nextcloud-pass.path;
      };

      settings = {
        trusted_domains = [ "nextcloud.${private.domains.vps}" "nextcloud.${private.domains.home}" "100.125.148.107" "192.168.66.21" ]; # add the tailscale server ip to the trusted domains
        overwriteProtocol = "https";
        maintenance_window_start = 2;
        opcache.interned_strings_buffer = 9;
        default_phone_region = "DE";
      };
    };

  ##############################################################################
  # SECRETS
  ##############################################################################

    sops.secrets.nextcloud-pass = mkIf (name == cfg.host) {
      owner = "nextcloud";
    };

  ##############################################################################
  # POSTGRES
  ##############################################################################

    # pinned: a major version change needs a pg_upgrade (see docs/inspirion-2026-11.md)
    services.postgresql.package = mkIf (name == cfg.host) (mkOverride 999 pkgs.postgresql_18);

  ##############################################################################
  # NGINX
  ##############################################################################

    services.nginx = mkIf (name == cfg.host) {
      enable = mkDefault true;
      virtualHosts = {
        "nextcloud.${private.domains.home}" = {
          forceSSL = true;
          useACMEHost = "${private.domains.home}";
          # listen = [{ addr = "127.0.0.1"; port = 8185; ssl = false; }];
          locations."/" = {
              # clientMaxBodySize = "1G";
            # proxyPass = "http://127.0.0.1";
          #     proxyWebsockets = true;
          #     extraConfig = ''
          #       proxy_redirect http://$host https://$host; # apparently required for apps: https://codeberg.org/balint/nixos-configs/src/branch/main/hosts/vps/nextcloud.nix
          #     '';
            # extraConfig = ''
            #   try_files $uri $uri/ /index.php$request_uri;
            # '';
            extraConfig = ''
              client_max_body_size 1G;
            '';
          };
        };
        # "_" = {
        #   listen = [{ addr = "0.0.0.0"; port = 8080; }];
        #   locations."/" = {
        #     proxyPass = "http://unix:/run/nextcloud/php-fpm.sock";
        #   };
        # };
      };
    };

  ##############################################################################
  # PROMETHEUS EXPORTER
  ##############################################################################

  # TODO
  
  ##############################################################################
  # FAIL2BAN
  ##############################################################################

    services.fail2ban = mkIf (cfg.fail2ban && name == cfg.host) {
      enable = mkDefault true;
      jails = {
        nextcloud.settings = {
          # START modification to work with syslog instead of logile
          backend = "systemd";
          journalmatch = "SYSLOG_IDENTIFIER=Nextcloud";
          # END modification to work with syslog instead of logile
          enabled = true;
          port = 443;
          protocol = "tcp";
          filter = "nextcloud";
          maxretry = 3;
          bantime = 86400;
          findtime = 43200;
        };
      };
    };

    environment.etc = mkIf (cfg.fail2ban && name == cfg.host) {
      # Adapted failregex for syslogs
      "fail2ban/filter.d/nextcloud.local".text = pkgs.lib.mkDefault (pkgs.lib.mkAfter ''
        [Definition]
        failregex = ^.*"remoteAddr":"&lt;HOST&gt;".*"message":"Login failed:
                    ^.*"remoteAddr":"&lt;HOST&gt;".*"message":"Two-factor challenge failed:
                    ^.*"remoteAddr":"&lt;HOST&gt;".*"message":"Trusted domain error.
      '');
    };
  
  ##############################################################################
  # SUBVOLUMES
  ##############################################################################

    marci.subvolumes.paths = mkIf (name == cfg.host) {
      ${config.services.nextcloud.home} = {
        requiredBy = map (s: "${s}.service") [ "nextcloud-setup" "phpfpm-nextcloud" "nextcloud-cron" "nextcloud-update-db" "nextcloud-update-plugins" ];
        owner = "nextcloud";
        group = "nextcloud";
        mode = "0750";
      };
    };

  ##############################################################################
  # POSTGRES DB EXPORT
  ##############################################################################

    services.postgresqlBackup = mkIf (cfg.backup.enable && (name == cfg.host)) {
      enable = mkDefault true;
      startAt = "*-*-* 04:05:00";
      location = "/${db-export-directory}";
      databases = [ "nextcloud" ];
    };

  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # BTRFS
  ##############################################################################

    # services.btrbk.instances.nextcloud.settings.volume."/".subvolume = mkIf (cfg.backup.enable && (name == cfg.host)) {
    #   "${service-dir}/nextcloud" = {
    #     snapshot_create = "always";
    #   };
    #   "${database-directory}" = {
    #     snapshot_create = "always";
    #   };
    #   "${db-export-directory}" = {
    #     snapshot_create = "always";
    #   };
    #   snapshot_dir = "/${snapshot-dir}/nextcloud";
    #   target = "ssh://${hosts.${cfg.backup.target}.tailscale-ip}/${backup-dir}/${name}/nextcloud";
    # };

    marci.services.btrbk = mkIf (cfg.backup.enable) {
      enable = true;

      instances."nextcloud".settings = mkIf (name == cfg.host) {
        volume."/" = {
          snapshot_dir = "/${snapshot-dir}/nextcloud";
          target = "ssh://${hosts.${cfg.backup.target}.tailscale-ip}/${backup-dir}/${name}/nextcloud";
          subvolume = {
            "${service-dir}/nextcloud" = {
              snapshot_create = "always";
            };
            "${database-directory}" = {
              snapshot_create = "always";
            };
            "${db-export-directory}" = {
              snapshot_create = "always";
            };
          };
        };
      };

  ##############################################################################
  # BTRFS ON TARGET
  ##############################################################################

      target = mkIf (name == cfg.backup.target) true;
    };

  };
}
