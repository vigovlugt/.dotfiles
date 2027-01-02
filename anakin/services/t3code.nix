{ pkgs, ... }:

{
  home-manager.users.vigovlugt.programs.t3code = {
    enable = true;
    package = pkgs.t3code.override { enableClaude = true; };
    server.enable = true;
  };

  services.caddy.virtualHosts."t3.vigovlugt.com".extraConfig = ''
    reverse_proxy 127.0.0.1:3773
  '';
}
