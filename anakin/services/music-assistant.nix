{ ... }:

{
  services.music-assistant = {
    enable = true;
    providers = [
      "spotify"
      "spotify_connect"
      "chromecast"
      "sonos"
      "universal_group"
    ];
  };

  # nixpkgs builds from source without Music Assistant's bundled app_secrets.json, so the
  # Spotify client ID is empty; use our own Spotify app (redirect URI https://music-assistant.io/callback)
  systemd.services.music-assistant.environment.MASS_APP_VAR_SPOTIFY_CLIENT_ID = "cff69f1a5dd44b599a69b3f0f3b13a44";

  services.caddy.virtualHosts."music-assistant.vigovlugt.com".extraConfig = ''
    reverse_proxy :8095
  '';
}
