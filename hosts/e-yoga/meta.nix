{ private }:

{
  user = "marci";
  graphics = "intel";
  tags = [ "desktop" ];
  sync-id = private.sync-ids.e-yoga;
  public-key = private.ssh-keys.e-yoga;

  deployment = {
    targetHost = null;
    allowLocalDeployment = true;
  };
}
