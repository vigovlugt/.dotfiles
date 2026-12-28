{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Mostly one developer, so read the changes before updating.
  # To update: change the version, set both hashes to lib.fakeHash and take the new ones from the build errors
  dav-mcp = pkgs.buildNpmPackage {
    pname = "dav-mcp";
    version = "6.0.0";

    src = pkgs.fetchFromGitHub {
      owner = "PhilflowIO";
      repo = "dav-mcp";
      rev = "b6b98fed9752175cff415af1dcea6135782035d6"; # v6.0.0
      hash = "sha256-6leR0IkjYxBMxkxC8/NTmd1MnIXxEdAWX7M6MU/q9y4=";
    };
    npmDepsHash = "sha256-CQjZewfDJGYjDv6mgtUI/lIJ5/B4ATjZcRVmarr1BrI=";
    dontNpmBuild = true;

    meta = {
      description = "MCP server for CalDAV and CardDAV";
      homepage = "https://github.com/PhilflowIO/dav-mcp";
      license = lib.licenses.mit;
      mainProgram = "dav-mcp";
    };
  };
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.radicale = {
    command = lib.getExe dav-mcp;
    env = {
      CALDAV_SERVER_URL = "https://radicale.vigovlugt.com";
      CALDAV_USERNAME = "vigovlugt";
      CALDAV_PASSWORD.file = "/run/agenix/radicale-password";
    };
  };
}
