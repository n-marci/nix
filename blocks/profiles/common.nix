{ config, pkgs, lib, ... }:

let
  inherit (config.marci.host) name user;
  cfg = config.marci.profiles.common;
  inherit (lib) mkForce mkEnableOption mkOption mkIf mkDefault types;
in
{

  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.profiles.common = {
    enable = mkEnableOption "Enable common configurations for all my hosts";
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

  ##############################################################################
  # ANTIVIRUS
  ##############################################################################

    services.clamav.updater.enable = true;

  ##############################################################################
  # SOPS-NIX SECRETS
  ##############################################################################

    sops = {
      defaultSopsFile = ../../secrets/${name}.yaml;
      defaultSopsFormat = "yaml";

      age.keyFile= "/home/${user}/.config/sops/age/keys.txt";
    };

  ##############################################################################
  # NIX
  ##############################################################################

    nix = {
      settings = {
        experimental-features = [ "nix-command" "flakes" ];
        auto-optimise-store = true;
      };
      gc = {
        automatic = true;
        dates = "weekly";
        options = mkDefault "--delete-older-than 7d";
      };
    };

    # nixpkgs.config.allowUnfree = true;

  ##############################################################################
  # USERS
  ##############################################################################

    users.users.${user} = {
      isNormalUser = true;
      description = "Marcel Neugebauer";
      extraGroups = [ "networkmanager" "wheel" ];
    };

  ##############################################################################
  # NETWORKING
  ##############################################################################

    # marci.configurations.networking.enable = true;
    networking.hostName = name;
    networking.firewall.allowedUDPPorts = [ 41641 3478 ]; # UDP for tailscale is blocked if not opened
    networking.firewall.allowedTCPPorts = [ 22000 38742 ]; # TCP for tailscale is blocked if not opened
    services.tailscale.enable = true;

  ##############################################################################
  # BASH & SHELL
  ##############################################################################

    environment = {
      variables = {
        HISTSIZE = "20000";
        HISTFILESIZE = "20000";
        EDITOR = "hx";
        XCURSOR_THEME="ComixCursors-Opaque-Black"; # not entirely sure if needed
      };
    };

    programs.fzf = {
      keybindings = true;
      fuzzyCompletion = true;
    };

  ##############################################################################
  # PKGS
  ##############################################################################

    environment.systemPackages = with pkgs; [
      # cli tools
      disko
      sops
      wget
      git
      tldr
      btop
      helix
      neovim
      clamav
      trashy
    ];

  ##############################################################################
  # LOCALIZATION & TIMEZONE
  ##############################################################################

    console.keyMap = "de";

    time.timeZone = "Europe/Berlin";
    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS = "de_DE.UTF-8";
        LC_IDENTIFICATION = "de_DE.UTF-8";
        LC_MEASUREMENT = "de_DE.UTF-8";
        LC_MONETARY = "de_DE.UTF-8";
        LC_NAME = "de_DE.UTF-8";
        LC_NUMERIC = "de_DE.UTF-8";
        LC_PAPER = "de_DE.UTF-8";
        LC_TELEPHONE = "de_DE.UTF-8";
        LC_TIME = "de_DE.UTF-8";
      };
    };

  ##############################################################################
  # ZRAM SWAP
  ##############################################################################

    # zram swap (info: https://libreddit.tiekoetter.com/r/linux/comments/11dkhz7/zswap_vs_zram_in_2023_whats_the_actual_practical/ ) 
    zramSwap.enable = true;
    zramSwap.memoryPercent = 200;
    boot.kernel.sysctl = { "vm.swappiness" = mkForce 80; };
  };
}
