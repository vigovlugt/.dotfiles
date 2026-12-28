{ pkgs, ... }:

{
  imports = [
    ../modules/home/base.nix
    ../modules/home/zsh.nix
    ../modules/home/git.nix
    ../modules/home/neovim.nix
    ../modules/home/zoxide.nix
    ../modules/home/karakeep.nix
    ../modules/home/mcp.nix
  ];

  # Remote Control sessions run in auto mode, so never let them delete bookmarks
  programs.claude-code = {
    mutableSettings = true; # keep settings.json writable for Claude Code itself
    settings.permissions.deny = map (tool: "mcp__plugin_hm_karakeep__${tool}") [
      "delete-bookmark"
      "delete-highlight"
      "delete-list"
      "delete-tag"
    ];
  };

  home.packages = with pkgs; [
    btop
    claude-code
  ];

  home.stateVersion = "24.11";
}
