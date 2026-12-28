{ pkgs, ... }:

{
  imports = [
    ../modules/home/base.nix
    ../modules/home/zsh.nix
    ../modules/home/git.nix
    ../modules/home/neovim.nix
    ../modules/home/zoxide.nix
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

  home.packages = with pkgs; [
    btop
    claude-code
  ];

  home.stateVersion = "24.11";
}
