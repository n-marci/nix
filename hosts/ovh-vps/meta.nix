{ private }:

{
  user = "marci";
  ip = private.ips.ovh-vps;
  tags = [ "vps" ];

  deployment = {
    targetHost = private.domains.vps;
    targetUser = "colmena";
    buildOnTarget = true;
  };
}
