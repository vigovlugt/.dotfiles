{ config, pkgs, ... }:

let
  googleOauth = config.age.secrets.vdirsyncer-google-oauth.path;
  jq = "${pkgs.jq}/bin/jq";
in
{
  age.secrets.vdirsyncer-google-oauth = {
    file = ../secrets/vdirsyncer-google-oauth.json.age;
    owner = "vdirsyncer";
    group = "vdirsyncer";
  };
  # The same file as in mcp.nix, which is only readable by vigovlugt
  age.secrets.vdirsyncer-radicale-password = {
    file = ../secrets/radicale-password.age;
    owner = "vdirsyncer";
    group = "vdirsyncer";
  };

  # Syncs the Radicale calendar with the Google calendar "Vigo en Emy", in both directions
  services.vdirsyncer = {
    enable = true;
    jobs.calendar = {
      # A fixed user instead of a dynamic one, so that it can own the secrets
      user = "vdirsyncer";
      group = "vdirsyncer";
      forceDiscover = true; # sync refuses to run before the first discover, and after config changes
      timerConfig.OnCalendar = "*:0/10";
      config = {
        pairs.calendar = {
          a = "radicale";
          b = "google";
          collections = [
            [
              "calendar"
              "calendar"
              "f03b3cb16a4b82c6c696b265787be116e574f743ad2ecb803e30dadfb6c6df81@group.calendar.google.com"
            ]
          ];
          conflict_resolution = "b wins"; # when both sides changed the same event
        };
        storages.radicale = {
          type = "caldav";
          url = "http://localhost:5232/";
          username = "vigovlugt";
          "password.fetch" = [
            "command"
            "${pkgs.coreutils}/bin/cat"
            config.age.secrets.vdirsyncer-radicale-password.path
          ];
        };
        storages.google = {
          type = "google_calendar";
          token_file = "/var/lib/vdirsyncer/calendar/google-token.json";
          "client_id.fetch" = [
            "command"
            jq
            "-r"
            ".client_id"
            googleOauth
          ];
          "client_secret.fetch" = [
            "command"
            jq
            "-r"
            ".client_secret"
            googleOauth
          ];
        };
      };
    };
  };

  # vdirsyncer wants to write new access tokens to its token file, so it can't use the secret directly.
  # The token is marked as expired, so that it gets a new access token with the refresh token
  systemd.services."vdirsyncer@calendar".preStart = ''
    umask 077
    ${jq} '{access_token: "expired", token_type: "Bearer", expires_at: 1, refresh_token}' ${googleOauth} > /var/lib/vdirsyncer/calendar/google-token.json
  '';

  users.users.vdirsyncer = {
    isSystemUser = true;
    group = "vdirsyncer";
  };
  users.groups.vdirsyncer = { };
}
