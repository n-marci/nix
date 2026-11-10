{ private }:

{
  graphics = "nvidia";
  tags = [ "desktop" ];
  sync-id = private.sync-ids.unicorn;

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
    allowLocalDeployment = true;
  };
}
