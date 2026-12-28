{ config, pkgs, ... }:

{
  imports = [
    ../modules/home/browse.nix
    ../modules/home/mcp.nix
  ];
}
