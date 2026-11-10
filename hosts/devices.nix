# devices without a nixos config in this repo, which still take part in the mesh

{ private }:

let
  inherit (private) sync-ids;
in
{
  ##############################################################################
  # HOMELAB
  ##############################################################################

  linc-n2 = {
    ip = "192.168.66.22";
    user = "marci";
    tags = [ "homelab" "storage" ];
  };

  ##############################################################################
  # PHONES
  ##############################################################################

  pixel-8 = {
    tags = [ "phone" ];
    sync-id = sync-ids.pixel-8;
  };

  pixel-8-whatsapp = {
    tags = [ "phone" ];
    sync-id = sync-ids.pixel-8-whatsapp;
  };

  pixel-8-banking = {
    tags = [ "phone" ];
    sync-id = sync-ids.pixel-8-banking;
  };

  s20-plus = {
    tags = [ "phone" ];
    sync-id = sync-ids.s20-plus;
  };

  s20-plus-wa = {
    tags = [ "phone" ];
    sync-id = sync-ids.s20-plus-wa;
  };

  note-9 = {
    tags = [ "phone" ];
    sync-id = sync-ids.note;
  };

  ##############################################################################
  # OTHER
  ##############################################################################

  nomad = {
    tags = [ "nomad" ];
    sync-id = sync-ids.nomad;
  };
}
