{ private }:

{
  user = "marci";
  ip = "192.168.66.21";
  tailscale-ip = "100.125.148.107";
  interface = "enp0s20u3";
  tags = [ "homelab" ];
  sync-id = private.sync-ids.inspirion;

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
