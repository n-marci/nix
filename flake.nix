  {

  ##############################################################################
  # DESCRIPTION
  ##############################################################################

  description = "Configuration for all my computing devices (I am missing the NixOS Phone still)";

  ##############################################################################
  # INPUTS
  ##############################################################################

  inputs = {
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-23.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      # url = "github:nix-community/home-manager/release-23.11";
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # quickshell = {
    #   url = "git+https://git.outfoxxed.me/quickshell/quickshell";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    colmena.url = "github:nix-community/colmena";
    flatpaks.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  ##############################################################################
  # OUTPUTS
  ##############################################################################

  outputs = inputs @ { self, nixpkgs, nixpkgs-stable, nixpkgs-unstable, sops-nix, home-manager, disko, microvm, colmena, flatpaks, ... }:
    let
      private = import ./private;
      hosts = import ./hosts/hosts.nix { inherit private; };
      stable = import nixpkgs-stable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
      unstable = import nixpkgs-unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
    in {
      # nixosConfigurations = {
      colmenaHive = colmena.lib.makeHive self.outputs.colmena;

      colmena = {
        meta = {
          nixpkgs = unstable;
          nodeNixpkgs = {
            unicorn = unstable;
            yoga = unstable;
            e-yoga = unstable;
            inspirion = unstable;
            ovh-vps = unstable;
          };
          nodeSpecialArgs = {
            unicorn = {
              name = "unicorn";
              user = hosts.unicorn.user;
              graphics = hosts.unicorn.graphics;
            };
            yoga = {
              user = hosts.yoga.user;
              graphics = hosts.yoga.graphics;
            };
            e-yoga = {
              user = hosts.e-yoga.user;
              graphics = hosts.e-yoga.graphics;
            };
            inspirion = {
              user = hosts.inspirion.user;
              ip = hosts.inspirion.ip;
              interface = hosts.inspirion.interface;
              service-dir = "var/lib";
              snapshot-dir = "var/snap";
              backup-dir = "srv/bkp";
            };
            linc-n2 = {
              user = hosts.linc-n2.user;
              ip = hosts.linc-n2.ip;
              interface = hosts.linc-n2.interface;
            };
            helix-s = {
              user = hosts.helix-s.user;
              ip = hosts.helix-s.ip;
              interface = hosts.helix-s.interface;
            };
            helix-b = {
              user = hosts.helix-b.user;
              ip = hosts.helix-b.ip;
              interface = hosts.helix-b.interface;
            };
            ovh-vps = {
              user = hosts.ovh-vps.user;
              ip = hosts.ovh-vps.ip;
              # interface = hosts.ovh-vps.interface;
            };
          };
          specialArgs = {
            stable = stable;
            unstable = unstable;
            sops-nix = sops-nix;
            private = private;
            hosts = hosts;
            # lts-kernel = stable.linuxPackages_6_6;
            latest-kernel = unstable.linuxPackages_latest;
            # quickshell = inputs.quickshell;
          };
        };
        
      # }

  ##############################################################################
  # DEFAULTS
  ##############################################################################

        defaults = {
          imports = [
            sops-nix.nixosModules.sops
          ];
        };

  ##############################################################################
  # DESKTOPS
  ##############################################################################

        unicorn = { name, ... }: {
          deployment = {
            targetUser = "colmena";
            buildOnTarget = true;
            allowLocalDeployment = true;
            targetHost = "unicorn";
            tags = hosts.unicorn.tags;
            # name = "unicorn";
            # keys = hosts.unicorn.keys;
          };

          imports = [
            ./hosts/unicorn/configuration.nix

            flatpaks.nixosModules.nix-flatpak
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs.flake-inputs = inputs;
            }
          ];
        };

        # yoga = { name, ... }: {
        #   deployment = {
        #     allowLocalDeployment = true;
        #     targetHost = null;
        #     tags = hosts.yoga.tags;
        #     # keys = hosts.yoga.keys;
        #   };

        #   imports = [
        #     ./hosts/yoga/configuration.nix

        #     flatpaks.nixosModules.nix-flatpak
        #     home-manager.nixosModules.home-manager {
        #       home-manager.useGlobalPkgs = true;
        #       home-manager.useUserPackages = true;
        #       home-manager.extraSpecialArgs.flake-inputs = inputs;
        #     }
        #   ];
        # };

        e-yoga = { name, ... }: {
          deployment = {
            allowLocalDeployment = true;
            targetHost = null;
            tags = hosts.e-yoga.tags;
            # keys = hosts.e-yoga.keys;
          };

          imports = [
            ./hosts/e-yoga/configuration.nix

            flatpaks.nixosModules.nix-flatpak
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs.flake-inputs = inputs;
            }
          ];
        };

        #   inherit system;

        #   specialArgs = {
        #     inherit inputs secrets system stable unstable vars;
        #     host = {
        #       hostName = "desktop";
        #     };
        #   };

        #   modules = [
        #     ./hosts/desktop
        #     ./configuration.nix 

        #     disko.nixosModules.disko
        #     home-manager.nixosModules.home-manager {
        #       home-manager.useGlobalPkgs = true;
        #       home-manager.useUserPackages = true;
        #       # home-manager.extraSpecialArgs = {
        #       #   inherit user inputs upkgs;
        #       # };
        #       # home-manager.users.${user} = {
        #       #   imports = [ ./home.nix ];
        #       # };
        #     }
        #   ];
        # };

  #       yoga = nixpkgs.lib.nixosSystem {
  #         inherit system;

  #         specialArgs = {
  #           inherit inputs secrets system stable unstable vars;
  #           host = {
  #             hostName = "yoga";
  #           };
  #         };

  #         modules = [
  #           ./hosts/yoga
  #           ./configuration.nix 

  #           disko.nixosModules.disko
  #           home-manager.nixosModules.home-manager {
  #             home-manager.useGlobalPkgs = true;
  #             home-manager.useUserPackages = true;
  #           }
  #         ];
  #       };

  ##############################################################################
  # HOMELAB
  ##############################################################################

        inspirion = { name, ... }: {
          deployment = {
            # allowLocalDeployment = true;
            # targetUser = hosts.inspirion.user; 
            targetUser = "colmena";
            buildOnTarget = true;
            tags = hosts.inspirion.tags;
          };

          imports = [
            ./hosts/inspirion/configuration.nix
            disko.nixosModules.disko
          ];
        };

        # linc-n2 = { name, ... }: {
        #   deployment = {
        #     # allowLocalDeployment = true;
        #     # targetUser = hosts.linc-n2.user; 
        #     targetUser = "colmena";
        #     buildOnTarget = true;
        #     tags = hosts.linc-n2.tags;
        #   };

        #   imports = [
        #     ./hosts/linc-n2/configuration.nix
        #   ];
        # };

        # helix-s = { name, ... }: {
        #   deployment = {
        #     # allowLocalDeployment = true;
        #     # targetUser = hosts.helix-s.user; 
        #     targetUser = "colmena";
        #     buildOnTarget = true;
        #     tags = hosts.helix-s.tags;
        #   };

        #   imports = [
        #     ./hosts/helix-s/configuration.nix
        #     disko.nixosModules.disko
        #   ];
        # };

        helix-b = { name, ... }: {
          deployment = {
            # allowLocalDeployment = true;
            # targetUser = hosts.helix-b.user; 
            targetUser = "colmena";
            buildOnTarget = true;
            tags = hosts.helix-b.tags;
          };

          imports = [
            ./hosts/helix-b/configuration.nix
            disko.nixosModules.disko
          ];
        };

  #       helix-s = nixpkgs-stable.lib.nixosSystem {
  #         inherit system;

  #         specialArgs = {
  #           inherit inputs secrets system stable unstable vars;
  #           host = {
  #             hostName = "helix-s";
  #           };
  #         };

  #         modules = [
  #           ./hosts/helix-s
  #           ./server.nix 

  #           home-manager.nixosModules.home-manager {
  #             home-manager.useGlobalPkgs = true;
  #             home-manager.useUserPackages = true;
  #           }

  #           { nixpkgs.config.pkgs = import nixpkgs-stable { inherit system; }; } # use stable nixpkgs
  #         ];
  #       };

  #       inspirion = nixpkgs-stable.lib.nixosSystem {
  #         inherit system;

  #         specialArgs = {
  #           inherit inputs secrets system stable unstable vars;
  #           host = {
  #             hostName = "inspirion";
  #           };
  #         };

  #         modules = [
  #           ./hosts/inspirion
  #           ./server.nix 

  #           home-manager.nixosModules.home-manager {
  #             home-manager.useGlobalPkgs = true;
  #             home-manager.useUserPackages = true;
  #           }

  #           { nixpkgs.config.pkgs = import nixpkgs-stable { inherit system; }; } # use stable nixpkgs
  #         ];
  #       };

  ##############################################################################
  # VPS
  ##############################################################################

        ovh-vps = { name, ... }: {
          deployment = {
            # allowLocalDeployment = true;
            # targetUser = hosts.inspirion.user; 
            targetHost = private.domains.vps;
            targetUser = "colmena";
            buildOnTarget = true; # don't build vps nix config on target
            tags = hosts.ovh-vps.tags;
            # keys = {
            #   "pangolin-env" = { keyFile = "/run/secrets/pangolin-env"; uploadAt = "post-activation"; };
            #   "traefik-env" = { keyFile = "/run/secrets/traefik-env"; uploadAt = "post-activation"; };
            # };
          };

          imports = [
            ./hosts/ovh-vps/configuration.nix
            disko.nixosModules.disko
          ];
        };

  ##############################################################################
  # VMs
  ##############################################################################

      };

  ##############################################################################
  # 
  ##############################################################################

      # diskoConfigurations = {
      #   helix-b = import ./hosts/helix-b/disks.nix;
      # };
  
      nixosConfigurations = {
        unicorn = nixpkgs.lib.nixosSystem {
          specialArgs = {

            inherit inputs private hosts stable unstable;
            user = hosts.unicorn.user;
            ip = hosts.unicorn.ip;
            interface = hosts.unicorn.interface;
            graphics = hosts.unicorn.graphics;
            name = "unicorn";
            deployment = {
              targetUser = "colmena";
            };
          };

          modules = [
            ./hosts/unicorn/initial-configuration.nix

            # disko.nixosModules.disko
            sops-nix.nixosModules.sops
            flatpaks.nixosModules.nix-flatpak
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs.flake-inputs = inputs;
            }
          ];
        };

        # yoga = nixpkgs.lib.nixosSystem {
        #   # inherit system;
        #   specialArgs = {

        #     inherit inputs private hosts stable unstable;
        #     # host = {
        #     #   hostName = "yoga";
        #     # };
        #   };

        #   modules = [
        #     ./hosts/yoga/configuration.nix

        #     # disko.nixosModules.disko
        #     sops-nix.nixosModules.sops
        #     flatpaks.nixosModules.nix-flatpak
        #     home-manager.nixosModules.home-manager {
        #       home-manager.useGlobalPkgs = true;
        #       home-manager.useUserPackages = true;
        #       home-manager.extraSpecialArgs.flake-inputs = inputs;
        #     }
        #   ];
        # };

        e-yoga = nixpkgs.lib.nixosSystem {
          # inherit system;
          specialArgs = {

            inherit inputs private hosts stable unstable;
            # host = {
            #   hostName = "e-yoga";
            # };
            user = hosts.e-yoga.user;
            ip = hosts.e-yoga.ip;
            interface = hosts.e-yoga.interface;
            graphics = hosts.e-yoga.graphics;

            name = "e-yoga";
            deployment = {
              targetUser = "colmena";
            };
          };

          modules = [
            ./hosts/e-yoga/initial-configuration.nix

            # disko.nixosModules.disko
            sops-nix.nixosModules.sops
            flatpaks.nixosModules.nix-flatpak
            home-manager.nixosModules.home-manager {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs.flake-inputs = inputs;
            }
          ];
        };

        helix-b = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs stable unstable sops-nix private hosts;
            user = hosts.helix-b.user;
            ip = hosts.helix-b.ip;
            interface = hosts.helix-b.interface;

            lts-kernel = stable.linuxPackages_6_6;

            name = "helix-b";
            deployment = {
              targetUser = "colmena";
            };
          };

          # _module.args = {
          #   user = hosts.helix-b.user;
          #   ip = hosts.helix-b.ip;
          #   interface = hosts.helix-b.interface;
          # };

          modules = [
            ./hosts/helix-b/initial-configuration.nix
            disko.nixosModules.disko
            sops-nix.nixosModules.sops
          ];
        };

        inspirion = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs stable unstable sops-nix private hosts;
            user = hosts.inspirion.user;
            ip = hosts.inspirion.ip;
            interface = hosts.inspirion.interface;

            lts-kernel = stable.linuxPackages_6_6;
            latest-kernel = unstable.linuxPackages_latest;

            name = "inspirion";
            deployment = {
              targetUser = "colmena";
            };
          };

          # _module.args = {
          #   user = hosts.inspirion.user;
          #   ip = hosts.inspirion.ip;
          #   interface = hosts.inspirion.interface;
          # };

          modules = [
            ./hosts/inspirion/initial-configuration.nix
            disko.nixosModules.disko
            sops-nix.nixosModules.sops
          ];
        };

        # yoga = { name, ... }: {
        #   deployment = {
        #     allowLocalDeployment = true;
        #     targetHost = null;
        #     tags = hosts.yoga.tags;
        #   };

        #   imports = [
        #     ./hosts/yoga/configuration.nix

        #     flatpaks.nixosModules.nix-flatpak
        #     home-manager.nixosModules.home-manager {
        #       home-manager.useGlobalPkgs = true;
        #       home-manager.useUserPackages = true;
        #       home-manager.extraSpecialArgs.flake-inputs = inputs;
        #     }
        #   ];
        # };
      };
    };
}
