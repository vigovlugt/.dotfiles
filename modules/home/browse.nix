{ lib, pkgs, ... }:

let
  # Not in nixpkgs. To update: change the version and take the new hash from
  # curl -s https://registry.npmjs.org/@opencode/browse-linux-x64/<version> | jq -r .dist.integrity
  browse = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "browse";
    version = "0.5.2";

    src = pkgs.fetchurl {
      url = "https://registry.npmjs.org/@opencode/browse-linux-x64/-/browse-linux-x64-${finalAttrs.version}.tgz";
      hash = "sha512-02J2r2Jdy2KEruchlARtzBcJ0/dQqxKVLNXSuLOWtCpJjZxFbevLQCoArV6oXgqbw6lwpsnXVKN06FwjX4pRhg==";
    };

    nativeBuildInputs = [
      pkgs.autoPatchelfHook
      pkgs.makeWrapper
    ];
    buildInputs = [ pkgs.stdenv.cc.cc.lib ];

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    # Nix manages the version, so browse must not update itself
    installPhase = ''
      runHook preInstall
      install -Dm755 bin/browse $out/bin/browse
      wrapProgram $out/bin/browse --set OPENCODE_BROWSER_AUTO_UPDATE off
      runHook postInstall
    '';

    meta = {
      description = "Lets AI agents use your real browser";
      homepage = "https://github.com/anomalyco/browse";
      license = lib.licenses.mit;
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = "browse";
    };
  });
in
{
  home.packages = [ browse ];

  # Needs a desktop browser, so this is separate from the servers in mcp.nix
  programs.mcp.servers.browse = {
    command = lib.getExe browse;
    args = [ "mcp" ];
  };

  # The add-on that connects Firefox to browse. Pairing is per profile: run `browse firefox --webext` once.
  programs.firefox.policies.ExtensionSettings."browse@anoma.ly" = {
    installation_mode = "normal_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/opencode-browse/latest.xpi";
  };
}
