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
}
