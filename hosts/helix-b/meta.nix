{ private }:

{
  ip = "dynamic"; # dynamic since otherwise i need to configure wifi manually
  tailscale-ip = "100.86.70.103";
  interface = "wlp6s0";
  age-key = private.age-keys.helix-b;
  tags = [ "homelab" "storage" "bkp" ];
  sync-id = private.sync-ids.helix-b;

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
