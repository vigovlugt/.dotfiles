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
    applications = {
      env.PATH = "$(PATH):$(HOME)/.local/bin";
      apps = [
        {
          name = "Desktop";
          image-path = "desktop.png";
        }
        {
          name = "Steam Big Picture";
          detached = [ "setsid steam steam://open/bigpicture" ];
          prep-cmd = [
            {
              do = "";
              undo = "setsid steam steam://close/bigpicture";
            }
          ];
          image-path = "steam.png";
        }
        {
          name = "Cyberpunk 2077";
          detached = [ "setsid steam steam://rungameid/1091500" ];
          image-path = "/home/vigovlugt/.config/sunshine/covers/cyberpunk-2077.png"; # not managed by Nix, optional
        }
      ];
    };
  };
}
