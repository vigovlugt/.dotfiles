{ lib, pkgs, ... }:

let
  # Not in nixpkgs. Community project, so read the changes before updating.
  # To update: change the version, set the hash to lib.fakeHash and take the new one from the build error
  immich-photo-manager = pkgs.python3Packages.buildPythonApplication {
    pname = "immich-photo-manager";
    version = "2.0.16";
    pyproject = true;

    src = pkgs.fetchFromGitHub {
      owner = "drolosoft";
      repo = "immich-photo-manager";
      rev = "4bc30f830f9582f5408f106b7d99942a6f469c7e"; # v2.0.16
      hash = "sha256-NDYanehb2RHpOPowxuzgXml27bjUyR1jz2ad5SanbSs=";
    };

    build-system = [ pkgs.python3Packages.hatchling ];
    dependencies = with pkgs.python3Packages; [
      av
      fpdf2
      httpx
      mcp
      uvicorn
    ];
    pythonImportsCheck = [ "immich_mcp_server.server" ];

    meta = {
      description = "MCP server for Immich";
      homepage = "https://github.com/drolosoft/immich-photo-manager";
      license = lib.licenses.mit;
      mainProgram = "immich-photo-manager";
    };
  };
in
{
  # Needs the host to provide the agenix secret
  programs.mcp.servers.immich = {
    command = lib.getExe immich-photo-manager;
    env = {
      IMMICH_BASE_URL = "https://immich.vigovlugt.com";
      IMMICH_API_KEY.file = "/run/agenix/immich-api-key";
    };
  };
}
