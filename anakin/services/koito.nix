{ config, ... }:

{
  age.secrets.koito-env.file = ../secrets/koito.env.age;

  # Data is in SQLite in /var/lib/private/koito. To import Spotify history, put the
  # Streaming_History_Audio_*.json files in its import/ folder and restart koito
  services.koito = {
    enable = true;
    environmentFile = config.age.secrets.koito-env.path;
  };

  # CVE-2026-72591: logged-in users can make the server request arbitrary URLs.
  # Not fixed upstream yet: https://github.com/gabehf/Koito/issues/423
  nixpkgs.config.permittedInsecurePackages = [ "koito-0.3.3" ];

  services.caddy.virtualHosts."koito.vigovlugt.com".extraConfig = ''
    reverse_proxy :4110
  '';
}
