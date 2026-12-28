{ lib, pkgs, ... }:

let
  # Google's access tokens last an hour, so get a new one on every connection. Claude Code also runs this again after a 401.
  gmailAuth = pkgs.writeShellApplication {
    name = "gmail-mcp-auth";
    runtimeInputs = [
      pkgs.curl
      pkgs.jq
    ];
    text = ''
      jq -r '. + {grant_type: "refresh_token"} | to_entries | map("\(.key)=\(.value | @uri)") | join("&")' /run/agenix/gmail-oauth \
        | curl -sS --fail --max-time 8 --data @- https://oauth2.googleapis.com/token \
        | jq '{Authorization: "Bearer \(.access_token)"}'
    '';
  };
in
{
  # Google's own server. Needs the host to provide the agenix secret.
  # Not in programs.mcp because opencode has no headersHelper, so it can't refresh the token
  programs.claude-code.mcpServers.gmail = {
    type = "http";
    url = "https://gmailmcp.googleapis.com/mcp/v1";
    headersHelper = lib.getExe gmailAuth;
  };
}
