{ private }:

{
  user = "marci";
  graphics = "nvidia";
  tags = [ "desktop" ];
  sync-id = private.sync-ids.unicorn;

  deployment = {
    targetHost = "unicorn";
    targetUser = "colmena";
    buildOnTarget = true;
    allowLocalDeployment = true;
  };
}
