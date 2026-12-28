{ config, ... }:

{
  # Data is in /var/lib/memos: SQLite database and uploaded files
  services.memos = {
    enable = true;
    # Replaces all of the module's default settings, so list every one that is needed
    settings = {
      MEMOS_ADDR = "127.0.0.1";
      MEMOS_PORT = "5230";
      MEMOS_DATA = config.services.memos.dataDir;
      MEMOS_DRIVER = "sqlite";
      MEMOS_INSTANCE_URL = "https://memos.vigovlugt.com";
    };
  };

  services.caddy.virtualHosts."memos.vigovlugt.com".extraConfig = ''
    reverse_proxy 127.0.0.1:5230
  '';
}
