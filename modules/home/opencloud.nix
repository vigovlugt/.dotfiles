{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Made by OpenCloud, but they call it a lab project: not for production, and it can change without notice.
  # To update: change the version, set both hashes to lib.fakeHash and take the new ones from the build errors
  opencloud-mcp = pkgs.buildGoModule (finalAttrs: {
    pname = "opencloud-mcp";
    version = "0.2.0";

    src = pkgs.fetchFromGitHub {
      owner = "opencloud-eu";
      repo = "opencloud-mcp";
      rev = "94bab8050f17de081636a3a43e16c2cd6e55d6b6"; # v0.2.0
      hash = "sha256-yevqJN0cQdhE8yOMieIHp8gWxXt5FC/ShVjHj4oOWpo=";
    };
    vendorHash = "sha256-6gkcSYyaD77ckbyAHC2JZiVBW8ZTi1lZbmWlvcZmEbw=";

    subPackages = [ "cmd/opencloud-mcp" ];
    ldflags = [ "-X main.version=${finalAttrs.version}" ];

    meta = {
      description = "MCP server for OpenCloud";
      homepage = "https://github.com/opencloud-eu/opencloud-mcp";
      license = lib.licenses.asl20;
      mainProgram = "opencloud-mcp";
    };
  });
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.opencloud = {
    command = lib.getExe opencloud-mcp;
    env = {
      OPENCLOUD_URL = "https://opencloud.vigovlugt.com";
      OPENCLOUD_USER = "vigovlugt";
      OPENCLOUD_APP_TOKEN.file = "/run/agenix/opencloud-token";
    };
  };
}
