{ pkgs, ... }:

let
  # Claude Code runs headersHelper to get the header, opencode fills in {file:...} itself.
  # Claude Code ignores the {file:...} value because headersHelper overrides it.
  bearerAuth = tokenFile: {
    headers.Authorization = "Bearer {file:${tokenFile}}";
    headersHelper = "${pkgs.writeShellScript "mcp-bearer-auth" ''
      printf '{"Authorization":"Bearer %s"}' "$(< ${tokenFile})"
    ''}";
  };
in
{
  # Shared by all coding agents; needs the host to provide the agenix secrets
  programs.mcp = {
    enable = true;
    servers = {
      memos = {
        url = "https://memos.vigovlugt.com/mcp";
      }
      // bearerAuth "/run/agenix/memos-token";
      # Read-only: timeline, latest location and visits
      dawarich = {
        url = "https://dawarich.vigovlugt.com/api/v1/mcp";
      }
      // bearerAuth "/run/agenix/dawarich-api-key";
      # Full access: devices, automations and Home Assistant itself. /api/mcp/assist has only the entities exposed to Assist
      home-assistant = {
        url = "https://hass.vigovlugt.com/api/mcp";
      }
      // bearerAuth "/run/agenix/home-assistant-token";
    };
  };

  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
  };

  programs.opencode = {
    enable = true;
    enableMcpIntegration = true;
  };
}
