{ ... }:

{
  # Memos access token "anakin-mcp", used by modules/home/mcp.nix
  age.secrets.memos-token = {
    file = ../secrets/memos-token.age;
    owner = "vigovlugt";
  };
  # The account's only API key, the same one as on cassian
  age.secrets.dawarich-api-key = {
    file = ../secrets/dawarich-api-key.age;
    owner = "vigovlugt";
  };
  # Karakeep API key "anakin-mcp", used by modules/home/karakeep.nix
  age.secrets.karakeep-api-key = {
    file = ../secrets/karakeep-api-key.age;
    owner = "vigovlugt";
  };
  # Home Assistant long-lived access token "anakin-mcp", used by modules/home/mcp.nix
  age.secrets.home-assistant-token = {
    file = ../secrets/home-assistant-token.age;
    owner = "vigovlugt";
  };
  # The account's only API token, the same one as on cassian, used by modules/home/paperless.nix
  age.secrets.paperless-token = {
    file = ../secrets/paperless-token.age;
    owner = "vigovlugt";
  };
  # The password from anakin's radicale-users.age, used by modules/home/radicale.nix
  age.secrets.radicale-password = {
    file = ../secrets/radicale-password.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/miniflux.nix
  age.secrets.miniflux-api-key = {
    file = ../secrets/miniflux-api-key.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/immich.nix
  age.secrets.immich-api-key = {
    file = ../secrets/immich-api-key.age;
    owner = "vigovlugt";
  };
  # Used by modules/home/opencloud.nix
  age.secrets.opencloud-token = {
    file = ../secrets/opencloud-token.age;
    owner = "vigovlugt";
  };
  # OAuth client and refresh token, the same ones as on cassian, used by modules/home/gmail.nix
  age.secrets.gmail-oauth = {
    file = ../secrets/gmail-oauth.json.age;
    owner = "vigovlugt";
  };
  # Password of vigo@vigovlugt.com, the same one as on cassian, used by modules/home/mxroute.nix
  age.secrets.mxroute-password = {
    file = ../secrets/mxroute-password.age;
    owner = "vigovlugt";
  };
}
