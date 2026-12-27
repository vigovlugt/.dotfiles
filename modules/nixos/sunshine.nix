{ pkgs, ... }:

{
  # Game stream host for Moonlight. Web UI: https://localhost:47990
  services.sunshine = {
    enable = true;
    # NVENC needs CUDA, without it Sunshine falls back to software encoding.
    # Not in the binary cache, so this is compiled locally.
    package = pkgs.sunshine.override { cudaSupport = true; };
    openFirewall = true;
    settings = {
      # wlroots screencopy, the default tries the portal which asks for permission on every start
      capture = "wlr";
    };
  };
}
