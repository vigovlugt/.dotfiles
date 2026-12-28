{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Has one developer, so read the changes before updating.
  # To update: change the version, set both hashes to lib.fakeHash and take the new ones from the build errors
  miniflux-mcp = pkgs.buildGoModule (finalAttrs: {
    pname = "miniflux-mcp";
    version = "0.9.1";

    src = pkgs.fetchFromGitHub {
      owner = "tssujt";
      repo = "miniflux-mcp";
      rev = "4129c17ba772f27146c99b439530faf18498b968"; # v0.9.1
      hash = "sha256-md3RhvdSCUU2cTiQ+jhvUAzVXxsCajqQl4PK8TXXC0Q=";
    };
    vendorHash = "sha256-JC85RlXq76PMZz1RJBAoN1j5QNaRpIEZz4cWVTvfDkY=";

    subPackages = [ "." ];
    ldflags = [ "-X main.Version=${finalAttrs.version}" ];

    meta = {
      description = "MCP server for Miniflux";
      homepage = "https://github.com/tssujt/miniflux-mcp";
      license = lib.licenses.mit;
      mainProgram = "miniflux-mcp";
    };
  });
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.miniflux = {
    command = lib.getExe miniflux-mcp;
    env = {
      MINIFLUX_URL = "https://miniflux.vigovlugt.com";
      MINIFLUX_API_KEY.file = "/run/agenix/miniflux-api-key";
    };
  };
}
