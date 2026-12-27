{ config, ... }:

{
  # Lines of user:password, encrypted by agenix, so the password can be looked up there
  age.secrets.radicale-users = {
    file = ../secrets/radicale-users.age;
    owner = "radicale";
    group = "radicale";
  };

  # Data is in /var/lib/radicale/collections
  services.radicale = {
    enable = true;
    settings = {
      auth = {
        type = "htpasswd";
        htpasswd_filename = config.age.secrets.radicale-users.path;
        htpasswd_encryption = "plain";
      };
    };
  };

  services.caddy.virtualHosts."radicale.vigovlugt.com".extraConfig = ''
    reverse_proxy :5232
  '';
}
