{ ... }:

{
  networking.networkmanager.enable = true;
  # Tailscale is trusted; on other networks only ports opened by a service are reachable.
  # Ports published by Docker bypass this.
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
  };

  systemd.services.NetworkManager-wait-online.enable = false;
}
