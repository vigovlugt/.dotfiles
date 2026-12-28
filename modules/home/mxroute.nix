{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Community project, so read the changes before updating.
  # The npm package has no lock file, so mxroute-package-lock.json is the one from the same release on GitHub.
  # To update: change the version, replace the lock file, set npmDepsHash to lib.fakeHash and take the new one from the
  # build error, and take the new hash from curl -s https://registry.npmjs.org/imap-mcp-server/<version> | jq -r .dist.integrity
  imap-mcp-server = pkgs.buildNpmPackage (finalAttrs: {
    pname = "imap-mcp-server";
    version = "2.4.0";

    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/imap-mcp-server/-/imap-mcp-server-${finalAttrs.version}.tgz";
      hash = "sha512-pW6d+yEpK4OB2ejcxED9vUNOk8FMXnhMC/p1SZoC0Dh6tu/dcgKulQa+pxYJ0FDhzFcZ+nox3pOjT3nPObvo8g==";
    };
    postPatch = "cp ${./mxroute-package-lock.json} package-lock.json";
    npmDepsHash = "sha256-or3At4N1KzLovn2DCxamyHnCUOu+jBs1td3oM61AFgI=";
    dontNpmBuild = true; # already built

    meta = {
      description = "MCP server for IMAP and SMTP";
      homepage = "https://github.com/nikolausm/imap-mcp-server";
      license = lib.licenses.mit;
      mainProgram = "imap-mcp-server";
    };
  });
in
{
  # The server only reads its accounts from this file. It is read-only, so agents can't add or change accounts.
  # The empty password is filled in from the environment variable below, which SMTP uses too
  home.file.".imap-mcp/accounts.json".text = builtins.toJSON [
    {
      id = "mxroute";
      name = "mxroute";
      host = "fusion.mxrouting.net";
      port = 993;
      tls = true;
      user = "vigo@vigovlugt.com";
      email = "vigo@vigovlugt.com";
      password = "";
      smtp = {
        host = "fusion.mxrouting.net";
        port = 465;
        secure = true;
      };
    }
  ];

  # Needs the host to provide the agenix secret
  programs.mcp.servers.mxroute = {
    command = lib.getExe imap-mcp-server;
    env.IMAP_MCP_ACCOUNT_MXROUTE_IMAP_PASSWORD.file = "/run/agenix/mxroute-password";
  };
}
