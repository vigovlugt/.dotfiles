{ ... }:

{
  # Memos access token "anakin-mcp", used by modules/home/mcp.nix
  age.secrets.memos-token = {
    file = ../secrets/memos-token.age;
    owner = "vigovlugt";
  };
}
