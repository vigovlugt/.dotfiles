{ config, lib, ... }:

{
  age.secrets.gatus-env.file = ../secrets/gatus.env.age;

  services.gatus = {
    enable = true;
    environmentFile = config.age.secrets.gatus-env.path;
    settings = {
      web = {
        address = "127.0.0.1";
        port = 3002;
      };
      storage = {
        type = "sqlite";
        path = "/var/lib/gatus/data.db";
      };
      alerting.email = {
        from = "vigovlugt@gmail.com";
        username = "vigovlugt@gmail.com";
        password = "\${GMAIL_APP_PASSWORD}"; # interpolated by Gatus from environmentFile
        host = "smtp.gmail.com";
        port = 587;
        to = "vigovlugt@gmail.com";
        default-alert = {
          failure-threshold = 3; # 3 failed checks in a row = ~3 minutes down
          success-threshold = 2;
          send-on-resolved = true;
        };
      };
      # One check per Caddy host, so new services are monitored automatically,
      # plus external sites (private ones get their host from environmentFile)
      endpoints = map (host: {
        name = lib.removeSuffix ".vigovlugt.com" host;
        url = "https://${host}";
        interval = "1m";
        conditions = [
          "[CONNECTED] == true" # timeouts would otherwise pass [STATUS] < 500 (status 0)
          "[STATUS] < 500"
          "[CERTIFICATE_EXPIRATION] > 168h"
        ];
        alerts = [ { type = "email"; } ];
      }) (builtins.attrNames config.services.caddy.virtualHosts ++ [
        "leagueofitems.com"
        "draftgap.com"
        "\${PRIVATE_SITE_1}"
      ]);
    };
  };

  services.caddy.virtualHosts."gatus.vigovlugt.com".extraConfig = ''
    reverse_proxy :3002
  '';
}
