{
  config,
  lib,
  pkgs,
  ...
}:

{
  age.secrets.multi-scrobbler-env.file = ../secrets/multi-scrobbler.env.age;

  # Sends Spotify plays to Koito; nixpkgs has the package but no module
  systemd.services.multi-scrobbler = {
    description = "multi-scrobbler";
    after = [
      "network-online.target"
      "koito.service"
    ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];

    environment = {
      PORT = "9078";
      BASE_URL = "https://multi-scrobbler.vigovlugt.com";
      ALLOWED_HOSTS = "multi-scrobbler.vigovlugt.com";
      TRUST_PROXY = "true";
      CONFIG_DIR = "/var/lib/multi-scrobbler";
      DATA_DIR = "/var/lib/multi-scrobbler";
      LOGS_DIR = "/var/lib/multi-scrobbler/logs";

      SPOTIFY_ID = "spotify";
      SPOTIFY_REDIRECT_URI = "https://multi-scrobbler.vigovlugt.com/callback";

      KOITO_ID = "koito";
      KOITO_URL = "http://127.0.0.1:4110";
      KOITO_USER = "vigovlugt";
    };

    serviceConfig = {
      ExecStart = lib.getExe pkgs.multi-scrobbler;
      EnvironmentFile = config.age.secrets.multi-scrobbler-env.path;
      DynamicUser = true;
      StateDirectory = "multi-scrobbler";
      StateDirectoryMode = "0700";
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      ProtectHome = true;
      PrivateDevices = true;
    };
  };

  services.caddy.virtualHosts."multi-scrobbler.vigovlugt.com".extraConfig = ''
    reverse_proxy :9078
  '';
}
