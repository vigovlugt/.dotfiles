{ config, ... }:

let
  cfg = config.services.dawarich;
in
{
  # Place names are off: reverse geocoding would send every location to an external service
  services.dawarich = {
    enable = true;
    localDomain = "dawarich.vigovlugt.com";
    configureNginx = false;
    webPort = null;
    unixSocket = "/run/dawarich/web.sock";
    environment.APPLICATION_PROTOCOL = "https";
  };
  systemd.sockets.dawarich-web.socketConfig.SocketGroup = config.services.caddy.group;

  services.caddy.virtualHosts."dawarich.vigovlugt.com".extraConfig = ''
    root * ${cfg.package}/public
    @static {
      file
      not path */
    }
    handle @static {
      file_server
    }
    handle {
      reverse_proxy unix/${cfg.unixSocket}
    }
  '';
}
