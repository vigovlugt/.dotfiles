{ config, pkgs, ... }:

{
  # Gatus runs on anakin, so it can't report anakin itself being down.
  # healthchecks.io emails when these pings stop.
  systemd.services.heartbeat = {
    description = "Ping healthchecks.io";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    serviceConfig = {
      Type = "oneshot";
      DynamicUser = true;
      EnvironmentFile = config.age.secrets.restic-env.path; # HEALTHCHECKSIO_PING_KEY
      ExecStart = "${pkgs.curl}/bin/curl -fsS -m 10 --retry 5 -o /dev/null https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-heartbeat";
    };
  };

  systemd.timers.heartbeat = {
    wantedBy = [ "timers.target" ];
    timerConfig.OnCalendar = "*:0/5";
  };
}
