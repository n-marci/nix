{ pkgs, config, unstable, ... }:

let
  inherit (config.marci.host) user;
in
{
  imports = [
    ./hardware-configuration.nix
    ./disks.nix
  ];

  ##############################################################################
  # PLAYGROUND
  ##############################################################################

  # hardware.i2c.enable = true;
  # boot.kernelModules = [ "i2c-dev" "ddcci_backlight" ];
  # boot.extraModulePackages = [ config.boot.kernelPackages.ddcci-driver ];
  # services.ddccontrol.enable = true;
  # environment.systemPackages = [ pkgs.ddcutil ];
  # services.udev.packages = [ pkgs.ddcutil ];

  # sops = {
  #   secrets.pangolin-env = {
  #     owner = "marci";
  #   }; # to be moved to pangolin.nix with mesh.nix managing that is only active on key holder (yoga)
  #   secrets.traefik-env = {
  #     owner = "marci";
  #   }; # to be moved to pangolin.nix with mesh.nix managing that is only active on key holder (yoga)
  # };
  # nix.settings.trusted-users = [ "marci" ];

  ##############################################################################
  # MARCI
  ##############################################################################

  marci = {
    profiles = {
      baremetal.enable = true;
      common.enable = true;
      gui.enable = true;
      mobile.enable = true;
    };

    configurations.plymouth.enable = true;

    # syncthing folders (and /var/lib/tailscale) as btrfs subvolumes, see blocks/services/subvolumes.nix
    subvolumes.enable = true;
  };

  ##############################################################################
  # BOOT
  ##############################################################################

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 0;

  boot.kernelPackages = unstable.linuxPackages_latest;

  ##############################################################################
  # STATE VERSION
  ##############################################################################

  system.stateVersion = "26.11"; # Did you read the comment?

  home-manager.users.${user} = {
    home = {
      stateVersion = "26.11";
    };

    programs = {
      home-manager.enable = true;
    };

    nix = {
      # package = pkgs.nix;
      settings.experimental-features = [ "nix-command" "flakes" ];
    };
  };

}
