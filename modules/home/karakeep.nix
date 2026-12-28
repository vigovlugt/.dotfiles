{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Keep the version equal to pkgs.karakeep. To update: change the version and take the new hash from
  # curl -s https://registry.npmjs.org/@karakeep/mcp/<version> | jq -r .dist.integrity
  karakeep-mcp = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "karakeep-mcp";
    version = "0.36.0";

    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/@karakeep/mcp/-/mcp-${finalAttrs.version}.tgz";
      hash = "sha512-nqBmopkomxukhCDxi5EXhcM/GPOIBBs9hlIYU6stFmVXOWyzatPMQct8I0Hhv4fJDNSi4SODYgBJ5Jm2mU+9mw==";
    };

    nativeBuildInputs = [ pkgs.makeWrapper ];

    dontConfigure = true;
    dontBuild = true;

    # dist/index.js bundles its dependencies; package.json marks it as an ES module
    installPhase = ''
      runHook preInstall
      install -Dm644 -t $out/lib/karakeep-mcp package.json
      install -Dm644 -t $out/lib/karakeep-mcp/dist dist/index.js
      makeWrapper ${lib.getExe pkgs.nodejs} $out/bin/karakeep-mcp --add-flags $out/lib/karakeep-mcp/dist/index.js
      runHook postInstall
    '';

    meta = {
      description = "MCP server for Karakeep";
      homepage = "https://github.com/karakeep-app/karakeep";
      license = lib.licenses.agpl3Only;
      mainProgram = "karakeep-mcp";
    };
  });
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.karakeep = {
    command = lib.getExe karakeep-mcp;
    env = {
      KARAKEEP_API_ADDR = "https://karakeep.vigovlugt.com";
      KARAKEEP_API_KEY.file = "/run/agenix/karakeep-api-key";
    };
  };
}
