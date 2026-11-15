{ private }:

{
  ip = "192.168.66.21";
  tailscale-ip = "100.125.148.107";
  public-key = private.ssh-keys.inspirion;
  interface = "enp0s20u3";
  tags = [ "homelab" ];
  sync-id = private.sync-ids.inspirion;
  # access = {
  #   "marci" = [ "e-yoga" ];
  #   "colmena" = [ "e-yoga" ];
  # };

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
