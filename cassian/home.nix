{ config, pkgs, ... }:

{
  imports = [
    ../modules/home/browse.nix
    ../modules/home/gmail.nix
    ../modules/home/karakeep.nix
    ../modules/home/immich.nix
    ../modules/home/mcp.nix
    ../modules/home/miniflux.nix
    ../modules/home/mxroute.nix
    ../modules/home/opencloud.nix
    ../modules/home/paperless.nix
    ../modules/home/radicale.nix
  ];
}
