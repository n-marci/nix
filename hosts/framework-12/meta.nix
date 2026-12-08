{ private }:

{
  graphics = "intel";
  age-key = private.age-keys.framework-12;
  tags = [ "desktop" ];
  sync-id = private.sync-ids.framework-12;
  public-key = private.ssh-keys.framework-12;

  deployment = {
    targetHost = null;
    allowLocalDeployment = true;
  };
}
