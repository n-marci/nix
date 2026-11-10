# syncthing config

{ config, lib, pkgs, hosts, ... }:

let
  inherit (config.marci.host) user name;
  service-dir = config.marci.host.dirs.service;
  snapshot-dir = config.marci.host.dirs.snapshot;
  backup-dir = config.marci.host.dirs.backup;
  cfg = config.marci.services.syncthing;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types elem;
  inherit (builtins) filter concatLists;
in
{
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.services.syncthing = {
    enable = mkEnableOption "Enable configuration for syncthing service";

    homes = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as end user devices";
    };

    servers = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as server devices with versioning and backup";
    };

    phones = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as phones";
    };

    whatsapp = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as a whatsapp device";
    };

    banking = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as a banking device";
    };

    notepad = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of devices which should be configured as a notepad device";
    };

    folders = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "list of folders which should be shared";
    };

    backup = {
      enable = mkEnableOption "Enable backup for syncthing directories";

      target = mkOption {
        type = types.str;
        default = "helix-b";
      };
    };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable && elem "${name}" (concatLists [ cfg.homes cfg.servers cfg.phones cfg.whatsapp ])) (
  let
    # devices = filter (x: x != "${name}") (concatLists [ cfg.homes cfg.servers cfg.other ]); # concatenete together all devices in the mesh and filter out the host
    devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.whatsapp ]);
    path =
      if (elem "${name}" cfg.homes) then "/home/${user}"
      else if (elem "${name}" cfg.servers) then "/${service-dir}/syncthing"
      else "/home/${user}";
    # folders stored as btrfs subvolumes on servers
    subvolumeFolders = filter (folder: elem folder cfg.folders) [ "nix" "secrets" "wallpapers" "obsidian" "phone" "signal" "whatsapp" ];
  in
  {
    services.syncthing = {
      enable = true;
      openDefaultPorts = true; # open firewall
      user = user;
      dataDir = path;
      # configDir = "/home/${user}/.config/syncthing";
      overrideDevices = true;
      overrideFolders = true;
      # key = "/run/keys/syncthing-key";
      # cert = "/run/keys/syncthing-cert";
      key = config.sops.secrets.syncthing-key.path;
      cert = config.sops.secrets.syncthing-cert.path;
      settings = {
  
    ##############################################################################
    # DEVICES
    ##############################################################################

        devices = {
          "inspirion" = { id = hosts.inspirion.sync-id; };
          "helix-b" = { id = hosts.helix-b.sync-id; };
          "unicorn" = { id = hosts.unicorn.sync-id; };
          "e-yoga" = { id = hosts.e-yoga.sync-id; };
          "note-9" = { id = hosts.note-9.sync-id; };
          "pixel-8" = { id = hosts.pixel-8.sync-id; };
          "pixel-8-whatsapp" = { id = hosts.pixel-8-whatsapp.sync-id; };
          "pixel-8-banking" = { id = hosts.pixel-8-banking.sync-id; };
          "nomad" = { id = hosts.nomad.sync-id; };
          "s20-plus" = { id = hosts.s20-plus.sync-id; };
          "s20-plus-wa" = { id = hosts.s20-plus-wa.sync-id; };
        };

    ##############################################################################
    # FOLDERS
    ##############################################################################

        folders = {

      ##############################################################################
      # NIX
      ##############################################################################

          "nix" = mkIf (elem "nix" cfg.folders && elem "${name}" devices) {
            path = "${path}/nix";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
          };

      ##############################################################################
      # SECRETS
      ##############################################################################

          "secrets" = mkIf (elem "secrets" cfg.folders && elem "${name}" devices) {
            path = "${path}/secrets";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.banking ]);
          };

      ##############################################################################
      # WALLPAPERS
      ##############################################################################

          "wallpapers" = mkIf (elem "wallpapers" cfg.folders && elem "${name}" devices) {
            path =
              if (elem "${name}" cfg.homes) then "${path}/Pictures/wallpapers"
              else if (elem "${name}" cfg.servers) then "${path}/wallpapers"
              else "${path}/Pictures/wallpapers";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
          };

      ##############################################################################
      # OBSIDIAN
      ##############################################################################

          "obsidian" = mkIf (elem "obsidian" cfg.folders && elem "${name}" devices) {
            path = "${path}/obsidian";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.notepad ]);
            versioning = mkIf (elem "${name}" cfg.servers) {
              type = "staggered";
              params = {
                cleanInterval = "3600";
                maxAge = "31536000";
              };
            };
          };

          # "life" = mkIf (elem "obsidian" cfg.folders && elem "${name}" devices) {
          #   path = "${path}/obsidian/life";
          #   devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.notepad ]);
          #   versioning = mkIf (elem "${name}" cfg.servers) {
          #     type = "staggered";
          #     params = {
          #       cleanInterval = "3600";
          #       maxAge = "31536000";
          #     };
          #   };
          # };

          # "work" = mkIf (elem "obsidian" cfg.folders && elem "${name}" devices) {
          #   path = "${path}/obsidian/work";
          #   devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.notepad cfg.work-devices ]);
          #   versioning = mkIf (elem "${name}" cfg.servers) {
          #     type = "staggered";
          #     params = {
          #       cleanInterval = "3600";
          #       maxAge = "31536000";
          #     };
          #   };
          # };

          # /* do i need private?
          # "private" = mkIf (elem "obsidian" cfg.folders && elem "${name}" devices) {
          #   path = "${path}/obsidian/private";
          #   devices = (concatLists [ cfg.homes cfg.servers cfg.phones cfg.work-devices ]);
          #   versioning = mkIf (elem "${name}" cfg.servers) {
          #     type = "staggered";
          #     params = {
          #       cleanInterval = "3600";
          #       maxAge = "31536000";
          #     };
          #   };
          # };
          # */

          # "archive" = mkIf (elem "obsidian" cfg.folders && elem "${name}" devices) {
          #   path = "${path}/obsidian/archive";
          #   devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
          #   versioning = mkIf (elem "${name}" cfg.servers) {
          #     type = "staggered";
          #     params = {
          #       cleanInterval = "3600";
          #       maxAge = "31536000";
          #     };
          #   };
          # };

      ##############################################################################
      # LOGSEQ
      ##############################################################################

          # "logseq" = mkIf (elem "logseq" cfg.folders && elem "${name}" devices) {
          #   path = "${path}/logseq";
          #   devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
          #   versioning = mkIf (elem "${name}" cfg.servers) {
          #     type = "staggered";
          #     params = {
          #       cleanInterval = "3600";
          #       maxAge = "31536000";
          #     };
          #   };
          # };

      ##############################################################################
      # PHONE
      ##############################################################################

          "phone" = mkIf (elem "phone" cfg.folders && elem "${name}" devices) {
            path = "${path}/phone";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
            versioning = mkIf (elem "${name}" cfg.servers) {
              type = "staggered";
              params = {
                cleanInterval = "3600";
                maxAge = "31536000";
              };
            };
          };

      ##############################################################################
      # SIGNAL
      ##############################################################################

          "signal" = mkIf (elem "signal" cfg.folders && elem "${name}" devices) {
            path = "${path}/signal";
            devices = (concatLists [ cfg.homes cfg.servers cfg.phones ]);
          };

      ##############################################################################
      # WHATSAPP
      ##############################################################################

          "whatsapp" = mkIf (elem "whatsapp" cfg.folders && elem "${name}" devices) {
            path = "${path}/whatsapp";
            devices = (concatLists [ cfg.homes cfg.servers cfg.whatsapp ]);
          };
        };
      };
    };

    ##############################################################################
    # SOPS-NIX SECRETS
    ##############################################################################

    sops = {
      secrets.syncthing-key = { };
      secrets.syncthing-cert = { };
    };

    ##############################################################################
    # SYMLINKS
    ##############################################################################

    systemd.tmpfiles.rules = mkIf (elem name cfg.servers) [
      "L /var/lib/syncthing/nix - - - - /home/${name}/nix"
      "L /var/lib/syncthing/secrets - - - - /home/${name}/secrets"
    ];

    ##############################################################################
    # IGNORE FILES
    ##############################################################################

    # home-manager.users.${user} = mkIf (config.fleet.syncthing.storeInBackupLocation == false) {
    #   home.file."sync/obsidian/.stignore".text = '' 
    #     .obsidian
    #   '';
    # };
    # systemd.tmpfiles.rules = mkIf (elem "${name}" cfg.servers) [
    #   "f /var/lib/syncthing/obsidian/.stignore 755 marci syncthing"
    #   "w /var/lib/syncthing/obsidian/.stignore - - - - .obsidian"
    # ];

    ##############################################################################
    # SUBVOLUMES
    ##############################################################################

    marci.subvolumes.paths = mkIf (elem name cfg.servers) (lib.listToAttrs (map (folder: {
      name = "${path}/${folder}";
      value = {
        requiredBy = [ "syncthing.service" "syncthing-init.service" ];
        owner = user;
        group = "syncthing";
      };
    }) subvolumeFolders));

  ##############################################################################
  # BTRFS ON HOST
  ##############################################################################

    marci.services.btrbk = mkIf (cfg.backup.enable) {
      enable = true;

      instances."btrbk".settings = mkIf (elem "${name}" cfg.servers)  {
        volume."/".subvolume = lib.genAttrs (map (folder: "${service-dir}/syncthing/${folder}") subvolumeFolders) (_: {
          snapshot_create = "always";
          snapshot_dir = "/${snapshot-dir}/syncthing";
          target = "ssh://${hosts.${cfg.backup.target}.tailscale-ip}/${backup-dir}/${name}/syncthing";
        });
      };

  ##############################################################################
  # BTRFS ON TARGET
  ##############################################################################

      target = mkIf (name == cfg.backup.target) true;
    };

  });
}
