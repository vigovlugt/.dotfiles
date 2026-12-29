{ config, pkgs, ... }:

{
  age.secrets.restic-env.file = ../secrets/restic.env.age;

  systemd.services.restic-backup = {
    description = "Restic Backup";

    path = [
      pkgs.restic
      pkgs.systemd
      pkgs.curl
    ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      EnvironmentFile = config.age.secrets.restic-env.path;

      ExecStartPre = "-${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup/start";
      ExecStopPost = "${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup/\${EXIT_STATUS}";
    };

    script = ''
      # dawarich-web.socket must stop too: a request would start Dawarich and PostgreSQL mid-backup
      echo "Stopping services..."
      systemctl stop opencloud postgresql immich-server syncthing paperless-web paperless-consumer paperless-scheduler paperless-task-queue karakeep-web karakeep-workers miniflux home-assistant matterjs-server koito multi-scrobbler dawarich-web.socket dawarich-web dawarich-sidekiq-all radicale memos

      trap "echo 'Restarting services...'; systemctl start opencloud postgresql immich-server syncthing paperless-web paperless-consumer paperless-scheduler paperless-task-queue karakeep-web karakeep-workers miniflux home-assistant matterjs-server koito multi-scrobbler dawarich-web.socket dawarich-web dawarich-sidekiq-all radicale memos" EXIT

      echo "Starting backup..."
      restic backup /var/lib/opencloud /var/lib/postgresql /var/lib/immich /var/lib/syncthing /var/lib/paperless /var/lib/karakeep /var/lib/hass /var/lib/private/matterjs-server /var/lib/private/koito /var/lib/private/multi-scrobbler /var/lib/dawarich /var/lib/radicale /var/lib/memos --exclude /var/lib/immich/thumbs --exclude /var/lib/immich/encoded-video
    '';
  };

  systemd.timers.restic-backup = {
    wantedBy = [ "timers.target" ];
    partOf = [ "restic-backup.service" ];
    timerConfig = {
      OnCalendar = "*-*-* 04:00:00";
      Persistent = true;
    };
  };

  systemd.services.restic-prune = {
    description = "Restic Prune";

    path = [
      pkgs.restic
      pkgs.curl
    ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      EnvironmentFile = config.age.secrets.restic-env.path;

      ExecStartPre = "-${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup-prune/start";
      ExecStopPost = "${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup-prune/\${EXIT_STATUS}";
    };

    script = ''
      # Group by host only: by default the paths count too, so every change to the backup paths would leave old snapshots behind forever
      restic forget --prune --group-by host --keep-last 7 --keep-daily 7 --keep-weekly 4 --keep-within-monthly 3m
    '';
  };

  systemd.timers.restic-prune = {
    description = "Run restic prune weekly";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  systemd.services.restic-check = {
    description = "Restic Check";

    path = [
      pkgs.restic
      pkgs.curl
    ];

    serviceConfig = {
      Type = "oneshot";
      User = "root";
      EnvironmentFile = config.age.secrets.restic-env.path;

      ExecStartPre = "-${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup-check/start";
      ExecStopPost = "${pkgs.curl}/bin/curl -sS -m 10 --retry 5 https://hc-ping.com/\${HEALTHCHECKSIO_PING_KEY}/anakin-backup-check/\${EXIT_STATUS}";
    };

    script = ''
      restic check
    '';
  };

  systemd.timers.restic-check = {
    description = "Run restic check monthly";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "monthly";
      Persistent = true;
    };
  };
}
