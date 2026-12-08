# who may log in where and who administrates the mesh

{ config, lib, ... }:

let
  cfg = config.marci.mesh;
  inherit (lib) mkIf;

  # full admins: ssh into every server and decrypt every sops file
  # after a change: nix run .#sops-config, then deploy the servers
  admins = [ "e-yoga" "unicorn" "framework-12" ];
in
{
  config = mkIf (cfg.enable) {
    marci.configurations.access = {
      enable = true;
      inherit admins;

      users = {
        marci.from = admins; # pixel-8 needs a public-key in hosts/others.nix first
        colmena.from = admins;
      };
    };
  };
}
