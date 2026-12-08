{ private }:

{
  ip = private.ips.ovh-vps;
  tailscale-ip = "100.99.53.22";
  age-key = private.age-keys.ovh-vps;
  tags = [ "vps" ];

  deployment = {
    targetHost = private.domains.vps;
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
