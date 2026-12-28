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
    servers.memos = {
      url = "https://memos.vigovlugt.com/mcp";
    }
    // bearerAuth "/run/agenix/memos-token";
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
