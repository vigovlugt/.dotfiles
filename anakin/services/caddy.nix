{ config, pkgs, ... }:

{
  age.secrets.caddy-env.file = ../secrets/caddy.env.age;

  services.caddy = {
    enable = true;
    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/cloudflare@v0.2.2" ];
      hash = "sha256-nVNQBiT5CsTBz8cVf5OCXBEwc7oD693DX2CClZCegTc=";
    };
    environmentFile = config.age.secrets.caddy-env.path;
    globalConfig = ''
      acme_dns cloudflare {env.CLOUDFLARE_API_TOKEN}
    '';
  };
}
