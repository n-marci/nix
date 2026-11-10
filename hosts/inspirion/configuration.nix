{ pkgs, unstable, ... }:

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

    # service state in /var/lib as btrfs subvolumes, archived when a service is disabled
    subvolumes.enable = true;
  };

  marci.services = {
    # syncthing = {
    #   enable = true;
    #   versioning = true;
    #   storeInBackupLocation = true;
    # };
    paperless = {
      enable = true;
      backup = true;
    };
    # nextcloud = {
    #   enable = true;
    #   backup = true;
    # };
    # immich = {
    #   enable = true;
    #   backup = true;
    # };
    # actualbudget = {
    #   enable = true;
    #   backup = true;
    # };
    adguard.enable = true;
    mealie = {
      enable = true;
      backup = true;
    };
    nginx.enable = true;
    # cockpit.enable = true;
    # traccar.enable = true;
    audiobookshelf.enable = true;

    ##############################################################################
    # backup services
    ##############################################################################

    # btrbk = {
    #   enable = true;
    #   node = "source";
    # };

    # postgresql backup
    # pg-bkp = {
    #   enable = true;
    #   databases = [ "nextcloud" "immich" ];
    # };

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
  # STATE VERSION
  ##############################################################################

  system.stateVersion = "23.11"; # Did you read the comment?

}
