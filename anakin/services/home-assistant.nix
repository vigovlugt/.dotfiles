{ ... }:

{
  services.home-assistant = {
    enable = true;
    extraComponents = [
      "google_translate" # TTS
      "met" # weather
      "isal" # better compression
      "samsungtv"
      "cast"
      "spotify"
      "mcp_server"
      "matter"
      "upnp" # router
      "thread" # discovered through the soundbar, which is the border router
    ];
    config = {
      default_config = { };
    };
  };

  services.matterjs-server = {
    enable = true;
    # must match the fabric the devices were paired with, otherwise a new one is created
    extraArgs = [
      "--vendorid=4939"
      "--fabricid=1"
    ];
  };

  networking.firewall.allowedTCPPorts = [ 8123 ]; # direct access over the LAN

  services.caddy.virtualHosts."hass.vigovlugt.com".extraConfig = ''
    reverse_proxy :8123
  '';
}
