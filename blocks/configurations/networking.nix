# networking config

{ config, lib, hosts, ... }:

let
  inherit (config.marci.host) name ip interface;
  cfg = config.marci.configurations.networking;
  inherit (lib) mkEnableOption mkOption mkIf mkDefault types optionalAttrs;
in
{
  
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.configurations.networking = {
    # enable = mkEnableOption "Enable networking";

    static = {
      enable = mkEnableOption "Enable static ip";
      ip = mkOption {
        type = types.str;
        default = ip;
      };
      interface = mkOption {
        type = types.nullOr types.str;
        default = interface;
      };
    };
    # static-ip = mkOption {
    #   type = types.str;
    #   default = ip;
    # };

    # interface = mkOption {
    #   type = types.str;
    #   default = interface;
    # };
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.static.enable && (cfg.static.ip != "dynamic") && (cfg.static.interface != null)) {
    networking = {
      # hostName = name;
      # firewall.enable = true;
      
  ##############################################################################
  # STATIC IP
  ##############################################################################

      defaultGateway = mkIf (cfg.static.enable) {
        address = "192.168.66.1";
        interface = cfg.static.interface;
      };
      nameservers = mkIf (cfg.static.enable) [
        # "192.168.66.21"
        "${hosts.inspirion.ip}"
        "9.9.9.9"
      ];
      interfaces.${cfg.static.interface}.ipv4.addresses = mkIf (cfg.static.enable) [{
        address = cfg.static.ip;
        prefixLength = 24;
      }];
    };
  };
}
