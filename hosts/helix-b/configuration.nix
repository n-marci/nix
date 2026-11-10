{ pkgs, lib, unstable, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disks.nix
  ];

  ##############################################################################
  # MARCI
  ##############################################################################

  marci = {
    profiles = {
      baremetal.enable = true;
      common.enable = true;
      server.enable = true;
    };

  ##############################################################################
  # RESCUE
  ##############################################################################

    services = {
      # immich = {
      #   enable = true;
      #   nodes = {
      #     service = [ "helix-b" ];
      #   };
      # };

      # nextcloud = {
      #   enable = true;
      #   host = "helix-b";
      # };
    };
  };
  
  disko.devices = {
    disk.internal = {
      content = {
        partitions = {
          root = {
            content = {
              extraArgs = [ ];
              subvolumes = {
                "@test" = {
                  mountpoint = "/var/lib/test";
                  mountOptions = [ "compress=zstd" "noatime" "nofail" ];
                };
                "@test2" = {
                  mountpoint = "/var/lib/test2";
                  mountOptions = [ "compress=zstd" "noatime" "nofail" ];
                };
                "@test3" = {
                  mountpoint = "/var/lib/test3";
                  mountOptions = [ "compress=zstd" "noatime" "nofail" ];
                };
              };
            };
          };
        };
      };
    };
  };

  # marci.services = {
  #   paperless = {
  #     enable = true;
  #   };
  #   nginx.enable = true;
  # };

  ##############################################################################
  # BOOT
  ##############################################################################

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  # set the timeout for the screen going dark - value in seconds
  boot.kernelParams = [ "consoleblank=120" ];

  boot.kernelPackages = unstable.linuxPackages_6_6;

  ##############################################################################
  # STORAGE SETUP
  ##############################################################################

  # fileSystems."/media/bkp" = {
  #   device = "/dev/disk/by-uuid/a6237260-b23e-49c2-963c-c9a9b97b5190";
  #   fsType = "btrfs";
  #   options = [
  #     "nofail" # Prevent system from failing if this drive doesn't mount
  #   ];
  # };

  ##############################################################################
  # NETWORKING
  ##############################################################################

  networking.networkmanager.enable = true; # needed cause helix-b is connected via wifi

  ##############################################################################
  # STATE VERSION
  ##############################################################################

  system.stateVersion = "24.05"; # Did you read the comment?

  ##############################################################################
  # WORKAROUNDS
  ##############################################################################

  # If tablet audio is very very low, change the driver intel uses

  # sudo nvim /etc/modprobe.d/snd-intel.conf
  # Add 'options snd-intel-dspcfg dsp_driver=3'
  # This will use SOF driver instead of sst or legacy driver

  # source: https://dev.to/archerallstars/i-have-been-using-fedora-36-for-a-month-here-is-my-review-2c1h
}
