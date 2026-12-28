{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Has one developer, so read the changes before updating. Keep the version close to pkgs.paperless-ngx.
  # To update: change the version, set both hashes to lib.fakeHash and take the new ones from the build errors
  paperless-ngx-mcp = pkgs.buildNpmPackage (finalAttrs: {
    pname = "paperless-ngx-mcp";
    version = "3.6.1";

    src = pkgs.fetchFromGitHub {
      owner = "cubinet-code";
      repo = "paperless-ngx-mcp";
      rev = "e195637560e669a6b0cab70043ecfe79bf385413"; # v3.6.1
      hash = "sha256-WYAfD4V+1xrLJmeYo8JT0ze4Iiv/VYI5zdElSql24RY=";
    };
    npmDepsHash = "sha256-b8kxq/kJ7346avZnRT8EX0hVPoWQJmpPSMIennOp7lY=";

    meta = {
      description = "MCP server for Paperless-ngx";
      homepage = "https://github.com/cubinet-code/paperless-ngx-mcp";
      license = lib.licenses.isc;
      mainProgram = "paperless-ngx-mcp";
    };
  });
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.paperless = {
    command = lib.getExe paperless-ngx-mcp;
    env = {
      PAPERLESS_URL = "https://paperless.vigovlugt.com";
      PAPERLESS_API_KEY.file = "/run/agenix/paperless-token";
      # Documents are written by strangers and can contain instructions for the agent,
      # so sending documents out, mass deletes and emptying the trash need approval
      PAPERLESS_APPROVAL = "ask";
    };
  };
}
