{ private }:

{
  graphics = "nvidia";
  age-key = private.age-keys.unicorn;
  tags = [ "desktop" ];
  sync-id = private.sync-ids.unicorn;
  public-key = private.ssh-keys.unicorn;

  deployment = {
    targetUser = "colmena";
    buildOnTarget = true;
    allowLocalDeployment = true;
  };
}
