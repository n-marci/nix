{ config, pkgs, unstable, modulesPath, hosts, private, ... }:

let
  inherit (config.marci.host) user;
  # inherit (private) emails;
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ./hardware-configuration.nix
    ./disk-config.nix
  ];

  ##############################################################################
  # MARCI
  ##############################################################################

  marci = {

    # TODO: merge config from nixos-anywhere-example and my colmena config
    # TODO: with the merge just include the basic disko config
    # TODO: look through modules if everything the common configurations work out
    # TODO: configure pangolin
    
    profiles = {
      common.enable = true; # common enables sops and tailscale. May be not necessary for the vps
    #   server.enable = true;
    };
  };

  nix.settings.trusted-users = [ "colmena" ];

  ##############################################################################
  # PANGOLIN
  ##############################################################################

  # services.pangolin = {
  #   enable = true;
  #   package = unstable.pkgs.fosrl-pangolin;
  #   openFirewall = true;
  #   baseDomain = "${private.domains.vps}";
  #   letsEncryptEmail = emails.web-de;
  #   environmentFile = "/run/keys/pangolin-env";
  #   dnsProvider = "ovh";
  #   settings = {
  #     domains.domain1 = {
  #       prefer_wildcard_cert = true;
  #     };
  #   };
  # };

  # services.traefik = {
  #   package = unstable.pkgs.traefik;
  #   environmentFiles = [ "/run/keys/traefik-env" ];
  # };

  ##############################################################################
  # BOOT
  ##############################################################################

  boot.loader.grub = {
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  # set the timeout for the screen going dark - value in seconds
  boot.kernelParams = [ "consoleblank=120" ];

  boot.kernelPackages = unstable.linuxPackages_latest;

  ##############################################################################
  # SSH
  ##############################################################################

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      # PermitRootLogin = "no";
    };
  };

  users.users = {
    root.openssh.authorizedKeys.keys = [ # allow user marci to login with my devices
      hosts.e-yoga.public-key
    ];

    ${user}.openssh.authorizedKeys.keys = [ # allow user marci to login with my devices
      hosts.e-yoga.public-key
    ];

    colmena = { # create priviliged user for the deployment of colmena
    # ${config.deployment.targetUser} = { # create priviliged user for the deployment of colmena
      isSystemUser = true;
      group = "colmena";
      # group = "${config.deployment.targetUser}";
      shell = pkgs.bashInteractive;
      openssh.authorizedKeys.keys = [
        hosts.e-yoga.public-key
      ];
    };
  };

  users.groups.colmena = { };
  # users.groups.${config.deployment.targetUser} = { };

  ##############################################################################
  # SECURITY
  ##############################################################################

  security.sudo.extraRules = [{
    users = [ "${config.deployment.targetUser}" ];
    commands = [{
      command = "ALL";
      options = [ "NOPASSWD" ];
    }];
  }];

  services.fail2ban.enable = true;

  ##############################################################################
  # STATE VERSION
  ##############################################################################

  system.stateVersion = "25.11"; # Did you read the comment?

}
