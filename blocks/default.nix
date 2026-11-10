# all building blocks - imported into every host, each block is off until enabled

{ inputs, ... }:

{
  imports = [
    inputs.sops-nix.nixosModules.sops
    inputs.disko.nixosModules.disko
    inputs.flatpaks.nixosModules.nix-flatpak
    inputs.home-manager.nixosModules.home-manager

    ./host.nix
    ./profiles
    ./configurations
    ./desktops
    ./programs
    ./services
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs.flake-inputs = inputs;
  };
}
