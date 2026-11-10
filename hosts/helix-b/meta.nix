{ private }:

{
  user = "marci";
  ip = "dynamic"; # dynamic since otherwise i need to configure wifi manually
  tailscale-ip = "100.83.225.75";
  interface = "wlp6s0";
  tags = [ "homelab" "storage" "bkp" ];
  sync-id = private.sync-ids.helix-b;

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
