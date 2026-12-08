# ssh access between hosts - who may log in where is set in mesh/access.nix

{ config, lib, hosts, ... }:

let
  inherit (config.marci.host) name;
  cfg = config.marci.configurations.access;
  inherit (lib) mkEnableOption mkOption mkIf types mapAttrs filterAttrs elem;
  inherit (types) listOf str nullOr attrsOf submodule;

  publicKey = device:
    (hosts.${device} or { }).public-key
      or (throw "marci.configurations.access: no host or public-key for ${device}");

  # to = null: every host running sshd
  isTarget = access:
    if access.to == null then config.services.openssh.enable else elem name access.to;
in
{
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.configurations.access = {
    enable = mkEnableOption "Enable ssh access between hosts";

    admins = mkOption {
      type = listOf str;
      default = [ ];
      description = "hosts with full admin rights, they can decrypt every sops file (read by `nix run .#sops-config`)";
    };

    users = mkOption {
      type = attrsOf (submodule {
        options = {
          from = mkOption {
            type = listOf str;
            default = [ ];
            description = "devices whose public-key may log in as this user";
          };

          to = mkOption {
            type = nullOr (listOf str);
            default = null;
            description = "hosts accepting the login, null for every host running sshd";
          };
        };
      });
      default = { };
      description = "users which may be logged into via ssh, the users themselves are created elsewhere";
    };
  };

  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {
    users.users = mapAttrs (_: access: {
      openssh.authorizedKeys.keys = map publicKey access.from;
    }) (filterAttrs (_: isTarget) cfg.users);
  };
}
