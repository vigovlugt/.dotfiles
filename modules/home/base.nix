{ ... }:

{
  home.username = "vigovlugt";
  home.homeDirectory = "/home/vigovlugt";

  programs.home-manager.enable = true;

  # No man home-configuration.nix, generating it slows down every evaluation
  manual.manpages.enable = false;
}
