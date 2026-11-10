# first installation (e.g. with nixos-anywhere) - set by mkHost for nixosConfigurations.<host>
# the regular host config without the mesh, plus everything needed to deploy with colmena afterwards

{ config, lib, pkgs, hosts, ... }:

let
  cfg = config.marci.profiles.install;
  inherit (config.marci.host) user;
  inherit (lib) mkEnableOption mkIf mkDefault mkForce;
in
{
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.profiles.install = {
    enable = mkEnableOption "Enable configuration for first installation";
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

    ##############################################################################
    # MARCI
    ##############################################################################

    marci = {
      # mesh services need the sops age key, which is only copied after the install
      mesh.enable = mkForce false;

      services.node-exporter.enable = true;
      configurations.virtualisation = {
        enable = true;
        tools = [ "docker" ];
      };
    };

    ##############################################################################
    # other services -REWRITE- ssh hardening as in newelle chat 5 server
    ##############################################################################

    # Disable suspend when closing the lid
    # systemd targets sleep.target, suspend.target, hibernate.target, hybrid-sleep.target
    # seem to already be masked for some reason
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchDocked = "ignore";
      HandleLidSwitchExternalPower = "ignore";
    };

    ##############################################################################
    # NIX
    ##############################################################################

    nix = {
      gc.options = "--delete-older-than 30d";
      # settings.trusted-users = [ "${user}" ]; # might be needed so I can enable colmena remote cache
    };

    ##############################################################################
    # SSH
    ##############################################################################

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    users.users = {
      ${user}.openssh.authorizedKeys.keys = [ # allow user marci to login with my devices
        hosts.e-yoga.public-key
      ];

      # colmena = { # create priviliged user for the deployment of colmena
      #   isNormalUser = true;
      # };
      colmena = { # create priviliged user for the deployment of colmena
        isSystemUser = true;
        group = "colmena";
        shell = mkDefault pkgs.bashInteractive; # also set by the server profile
        openssh.authorizedKeys.keys = [
          hosts.e-yoga.public-key
        ];
      };
    };

    users.groups.colmena = { };

    ##############################################################################
    # SECURITY
    ##############################################################################

    security.sudo.extraRules = [{
      users = [ "colmena" ];
      commands = [{
        command = "ALL";
        options = [ "NOPASSWD" ];
      }];
    }];
    # security.sudo.extraRules = [{
    #   users = [ "${user}" ];
    #   commands = [{
    #     command = "/run/current-system/sw/bin/nixos-rebuild";
    #     options = [ "NOPASSWD" ];
    #   }
    #   {
    #     command = "/run/current-system/sw/bin/switch-to-configuration";
    #     options = [ "NOPASSWD" ];
    #   }
    #   {
    #     command = "/nix/store/*/bin/switch-to-configuration";
    #     options = [ "NOPASSWD" ];
    #   }
    #   {
    #     command = "/run/current-system/sw/bin/systemctl";
    #     options = [ "NOPASSWD" ];
    #   }];
    # }];

    ##############################################################################
    # NETWORKING
    ##############################################################################

    marci.configurations.networking.static.enable = true;
    services.tailscale = {
      # enable = true; # already enabled in common.nix
      # authKeyFile = config.sops.secrets.tailscale-homelab-auth-key-one-time.path;
      # extraUpFlags = [ "--ssh" ];
      extraSetFlags = mkDefault [ "--advertise-exit-node" "--advertise-routes=100.0.0.0/8,192.168.66.0/24" ]; # advertise routes for my tailnet and local network
      extraUpFlags = mkDefault [ "--ssh" "--accept-routes" ];
      useRoutingFeatures = mkDefault "server"; # enable ip forwarding needed for exit node
        # -> used it in proxmox and I was able to use nextcloud
        # - maybe different scenario tho, since there tailscale was inside container - now it is on the host
    };

    ##############################################################################
    # SECRETS
    ##############################################################################

    # sops = {
    #   secrets.tailscale-homelab-auth-key-one-time = { };
    # };

  };
}
