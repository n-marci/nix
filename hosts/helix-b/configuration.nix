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
  };
  
  ##############################################################################
  # BOOT
  ##############################################################################

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  # set the timeout for the screen going dark - value in seconds
  boot.kernelParams = [ "consoleblank=120" ];

  boot.kernelPackages = unstable.linuxPackages_latest;

  ##############################################################################
  # STORAGE SETUP
  ##############################################################################

  # external usb disk (WD My Passport 4TB) for the btrbk backups of the mesh
  # not in disko on purpose, so a reinstall never formats the backups
  # formatted once by hand: mkfs.btrfs -L backup <part> && btrfs subvolume create <mnt>/@backup
  fileSystems."/srv/backup" = {
    device = "/dev/disk/by-uuid/bfe19638-5bca-4d17-a848-d0bc0533ed8e";
    fsType = "btrfs";
    options = [
      "subvol=@backup"
      "compress=zstd"
      "noatime"
      "nofail" # Prevent system from failing if this drive doesn't mount
      "x-systemd.device-timeout=10s"
    ];
  };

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
