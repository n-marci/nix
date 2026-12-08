{ private }:

{
  graphics = "intel";
  age-key = private.age-keys.e-yoga;
  tags = [ "desktop" ];
  sync-id = private.sync-ids.e-yoga;
  public-key = private.ssh-keys.e-yoga;

  deployment = {
    targetHost = null;
    allowLocalDeployment = true;
  };
}
