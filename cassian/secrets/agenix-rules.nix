# Used by the agenix CLI only, not imported into the NixOS config.
# Edit a secret: cd cassian/secrets && agenix -e memos-token.age
let
  cassian = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMMoSFdoJdNFgDvjxrlGZW+oi8mOZA++9g4wI3t8oTPJ";
in
{
  "memos-token.age".publicKeys = [ cassian ];
  "dawarich-api-key.age".publicKeys = [ cassian ];
  "karakeep-api-key.age".publicKeys = [ cassian ];
  "home-assistant-token.age".publicKeys = [ cassian ];
  "paperless-token.age".publicKeys = [ cassian ];
  "radicale-password.age".publicKeys = [ cassian ];
  "miniflux-api-key.age".publicKeys = [ cassian ];
  "immich-api-key.age".publicKeys = [ cassian ];
  "opencloud-token.age".publicKeys = [ cassian ];
  "gmail-oauth.json.age".publicKeys = [ cassian ];
  "mxroute-password.age".publicKeys = [ cassian ];
}
