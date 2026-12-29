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
    ];
    config = {
      default_config = { };
      http = {
        base_url = "https://hass.vigovlugt.com";
        use_x_forwarded_for = true;
        trusted_proxies = "127.0.0.1";
      };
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
