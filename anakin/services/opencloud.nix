{ config, pkgs, ... }:

{
  age.secrets.opencloud-env.file = ../secrets/opencloud.env.age;

  services.opencloud = {
    enable = true;
    package = pkgs.opencloud;
    environmentFile = config.age.secrets.opencloud-env.path;
    environment = {
      PROXY_TLS = "false";
    };
    url = "https://opencloud.vigovlugt.com";
  };

  services.caddy.virtualHosts."opencloud.vigovlugt.com".extraConfig = ''
    reverse_proxy :9200
  '';
}
