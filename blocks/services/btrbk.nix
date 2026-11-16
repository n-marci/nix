# btrbk config

{ config, pkgs, lib, hosts, private, nodes, ... }:

let
  inherit (config.marci.host) name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.btrbk;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault mkMerge mapAttrsToList attrNames attrValues types;

  # all string values of `key` anywhere in a (nested) btrbk settings attrset
  findKey = key: v:
    if lib.isAttrs v then
      lib.concatLists (mapAttrsToList (k: v':
        if k == key && lib.isString v' then [ v' ] else findKey key v'
      ) v)
    else [ ];

  findInInstances = key: instances: lib.concatMap (i: findKey key i.settings) (attrValues instances);

  isSource = lib.any (i: i.settings != { }) (attrValues cfg.instances);
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.btrbk = {
    enable = mkEnableOption "Enable btrbk";

    instances = mkOption {
      # type = types.str;
      # default = "btrbk";
      type = types.attrsOf (types.submodule ({
        options = {
          # instance = mkOption {
          #   type = types.str;
          #   default = "btrbk";
          # };
          # 
          # enable = mkEnableOption "Enable specific instance of btrbk";

          settings = mkOption {
            type = types.attrsOf types.anything; # merges nested attrs, so several services can share an instance
            default = { };
          };

        };
      }));
      default = { };
    };

    target = mkEnableOption "Enable target configuration for btrbk";

    publicKey = mkOption {
      type = types.str;
      default = private.ssh-keys.btrbk-inspirion;
    };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkMerge [

  ##############################################################################
  # SNAPSHOT DIRECTORIES
  ##############################################################################

    # btrbk aborts if a snapshot_dir does not exist, so create every one that is configured
    {
      systemd.tmpfiles.rules = let
        dirs = lib.unique (findInInstances "snapshot_dir" config.services.btrbk.instances);
      in map (dir: "d ${dir} 0755 root root - -") dirs;
    }

    (mkIf (cfg.enable) {

    # assertions = [{
    #   assertion = !(cfg.source && cfg.target);
    #   message = "Node must be either `source` or `target`, not both";
    # }];

  ##############################################################################
  # SOURCE SERVICE
  ##############################################################################

    services.btrbk.instances = mkMerge (
      mapAttrsToList (instance: cfg: mkIf (attrNames cfg.settings != [ ]) {
        ${instance} = {
          onCalendar = "hourly";
          settings = cfg.settings // {
            # good explanation on gentoo wiki https://wiki.calculate-linux.org/btrbk
            preserve_hour_of_day = "0"; # the daily backup is the first one after midnight
            preserve_day_of_week = "monday"; # Monday is the first day of week
            snapshot_preserve_min = "1d"; # preserve all temporary snapshots for at least one day
            snapshot_preserve = "14d 8w 6m 1y"; # preserve 14 latest daily, 8 weekly, 6 monthly, 1 annual snapshots
            target_preserve_min = "no"; # do not preserve temporary snapshots
            target_preserve = "6d 4w 6m 1y"; # preserve 6 latest daily, 4 weekly, 6 monthly, 1 annual snapshots
            stream_compress = "zstd";
            backend_remote = "btrfs-progs-sudo"; # so that i dont need root login for send
            ssh_user = "btrbk"; # so that i dont need root login for send
            ssh_identity = config.sops.secrets.btrbk-ssh-key.path;

            # volume."/".subvolume = {

            # };
          };
        };
      })
      cfg.instances
    );

    # private key of the btrbk user, its public key is authorized on the target (publicKey)
    sops.secrets.btrbk-ssh-key = mkIf isSource {
      owner = "btrbk";
      mode = "0400";
    };

  ##############################################################################
  # SOURCE SECURITY
  ##############################################################################

    security.sudo = mkIf (!cfg.target) {
      enable = true;
      extraRules = [{
        commands = [{
        command = "${pkgs.coreutils-full}/bin/test";
        options = [ "NOPASSWD" ];
      }
      {
        command = "${pkgs.coreutils-full}/bin/readlink";
        options = [ "NOPASSWD" ];
      }
      {
        command = "${pkgs.btrfs-progs}/bin/btrfs";
        options = [ "NOPASSWD" ];
      }];
        users = [ "btrbk" ];
      }];
      extraConfig = with pkgs; ''
        Defaults:picloud secure_path="${lib.makeBinPath [
          btrfs-progs coreutils-full
       ]}:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
      '';
    };

  ##############################################################################
  # DISKO
  ##############################################################################

  # TODO
  
  ##############################################################################
  # DISKO ON BTRFS TARGET
  ##############################################################################

  # TODO
  
  ##############################################################################
  # TARGET DIRECTORIES
  ##############################################################################

    # btrbk only receives into existing directories, so create every target
    # directory that any node of the mesh sends to this host
    # not via tmpfiles: if the backup disk is missing the directories must not
    # be created on the root filesystem, so this unit fails instead
    systemd.services.btrbk-target-dirs = mkIf (cfg.target) (let
      prefix = "ssh://${config.marci.host.tailscale-ip}/";
      targets = lib.concatMap (node: findInInstances "target" node.config.services.btrbk.instances) (attrValues nodes);
      dirs = lib.unique (map (lib.removePrefix prefix) (lib.filter (lib.hasPrefix prefix) targets));
    in {
      description = "Create btrbk target directories";
      wantedBy = [ "multi-user.target" ];
      unitConfig.RequiresMountsFor = [ "/${backup-dir}" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArgs (map (dir: "/${dir}") dirs)}";
      };
    });

  ##############################################################################
  # TARGET USER
  ##############################################################################

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.btrbk = mkIf (cfg.target) {
      isSystemUser = true;
      description = "Btrbk ssh user";
      hashedPassword = "$y$j9T$zLd4QQEe0StSokJHXbxby1$v.7TpY9aVKPGHC.rYoMmHKZnIDny7ZiKjQ9BvUs19v7";
    };

    services.btrbk.sshAccess = mkIf (cfg.target) [{
      key = cfg.publicKey;
      roles = [ "info" "source" "target" "delete" "snapshot" "send" "receive" ];
    }];
    })
  ];
}
