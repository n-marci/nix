{ config, lib, pkgs, stable, ... }:

let
  cfg = config.marci.profiles.gui;
  inherit (lib) mkEnableOption mkIf;
in
{
  ##############################################################################
  # OPTIONS
  ##############################################################################

  options.marci.profiles.gui = {
    enable = mkEnableOption "Enable configuration for gui host";
  };
  
  ##############################################################################
  # CONFIG
  ##############################################################################

  config = mkIf (cfg.enable) {

  ##############################################################################
  # MARCI
  ##############################################################################

    marci = {
      programs = {
        bash.enable = true;
        flatpak.enable = true;
        git.enable = true;
        helix.enable = true;
        vscodium.enable = true;
        zathura.enable = true;

        direnv.enable = false;
      };

      desktops = {
        gnome.enable = true;
        niri.enable = true;
        dms-shell.enable = true;
      };

      configurations = {
        virtualisation.enable = true;
        fonts.enable = true;
        graphics.enable = true;
        audio.enable = true;
        printer.enable = true;
      };
    };

  ##############################################################################
  # LOGITECH MOUSE
  ##############################################################################

    services.ratbagd.enable = true;

    services.keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = [ "*" ];
          settings = {
            main = {
              "stop" = "overload(meta, f12)";
              "leftmeta" = "overload(meta, f12)";
            };
          };
        };
      };
    };

  ##############################################################################
  # BLUETOOTH
  ##############################################################################

    # hardware.bluetooth.settings = {
    #   General = {
    #     Experimental = true;
    #   };
    # };

    # services.pipewire.wireplumber.extraConfig = {
    #   "bluetooth" = {
    #     "monitor.bluez.properties" = {
    #       "bluez5.codecs" = [ "sbc" "sbc_xq" "aac" "aptx" "aptx_hd" ];
    #     };
    #   };
    # };

  ##############################################################################
  # NETWORKING
  ##############################################################################

  networking.stevenblack = {
    enable = true;
    block = [ "gambling" "porn" ];
  };

  ##############################################################################
  # PKGS
  ##############################################################################

    environment.systemPackages = (with pkgs; [

      ###################
      # playground
      ###################

      # kando # also need to add gnomeExtensions.kando-integration
      nextcloud-client
      signal-desktop
      # hyphanet

      # screenshot and screenshot editing tools
      # swappy
      # satty
      flameshot

      luminance # control brightness of external monitors
      # android-tools # to install grapheneos as non root
    
      ###################
      # cli tools
      ###################
    
      pdfgrep
      wl-clipboard
      mpv
      ttyper
      ntfs3g
      ghostscript
      imagemagick
      ffmpeg
      fzf
      zellij
      colmena

      translate-shell  # move to script if i write a nixpkg for it
      # python311Packages.gtts
      python312Packages.langid
      keyd  # key remapper for my sweet super key on the mouse button
      # piper-tts

      # shell-gpt
      # aichat
      opencode
      # llm
      inotify-tools
      # waypipe
      # mesa

      ###################
      # ai
      ###################

      mcp-nixos
      opencode-desktop
      # jan # added it as flatpak app

      ###################
      # engineering
      ###################

      # kicad-small
      # simulide

      # LLMs
      # newelle
    
      ###################
      # eye candy cli
      ###################

      # cli-visualizer  # it is no longer available on github :((
      scope-tui # run with perfect settings on yoga: scope-tui -s 0.25 -r 96000 pulse pipewire.monitor

      ###################
      # language servers
      ###################
    
      nil # nix lsp
      clang-tools  # c lsp
      # python312Packages.python-lsp-server  # python lsp (unfort. there is no 'latest' option)
      marksman  # markdown lsp
      # nodePackages.bash-language-server  # bash lsp
      cmake-language-server  # cmake lsp
      # texlab
      # bibtex-tidy
      # ltex-ls
      # arduino-language-server
      ruff
      # python313Packages.python-lsp-ruff # took it out because build problems

      ###################
      # virtualisation
      ###################

      distrobox
      # virt-manager
      # winboat # windows apps
      # freerdp

      ###################
      # terminals 
      ###################

      gnome-terminal
      # ptyxis
      ghostty
      # alacritty

      ###################
      # utilities
      ###################
    
      file-roller

      ###################
      # images
      ###################
    
      # inkscape
      # gimp
      # oculante
      drawio
      gradia

      ###################
      # audio
      ###################
    
      spotify
      # helvum
      qpwgraph
      # alsa-lib
      # alsa-utils

      ###################
      # documents
      ###################
    
      libreoffice
      xournalpp
      rnote                  # https://github.com/flxzt/rnote
      # zotero
      # papers
      # gscan2pdf
      # naps2 # scanning application - wanted to try it out instead of gscan2pdf

      ###################
      # browser
      ###################
    
      # firefox
      # librewolf
      brave

      ###################
      # gui program
      ###################

      thunderbird
      # remmina
      keepassxc
      gnome-extension-manager
      # freecad
      # alpaca
      # (blender.override {
      #   cudaSupport = true;
      # })
      kdePackages.kasts
    
      ###################
      # cursors
      ###################

      comixcursors.Opaque_Black
      bibata-cursors-translucent
    
    ]) ++ (with stable; [
      htop # dummy pkg so I can have stable pkgs
    
      ###################
      # build problems in unstable
      ###################

      # gscan2pdf
      # shell-gpt
      # thunderbird
      # libreoffice-still
    
      ###################
      # source build in unstable
      ###################

      # ...
    ]);

  };
}
