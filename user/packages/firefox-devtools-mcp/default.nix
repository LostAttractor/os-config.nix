{
  lib,
  bash,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  firefox,
  geckodriver,
}:
buildNpmPackage (finalAttrs: {
  pname = "firefox-devtools-mcp";
  version = "0.10.5";
  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "firefox-devtools-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dYdgfPWdjskuqBzw+Kp76atQQ4y4W3rbLLaePkNdKfw=";
  };
  npmDepsHash = "sha256-/CW83QPNvjAdxtlfHexRfRLpay/cvlz4JXt8jL6vad8=";

  nativeBuildInputs = [ makeWrapper ];
  # The geckodriver npm install script would otherwise download an unmanaged binary.
  npmFlags = [ "--ignore-scripts" ];

  # Node is supplied by buildNpmPackage. Selenium Manager also invokes sh to
  # discover browser/driver versions, so provide it even with an otherwise empty PATH.
  postInstall = ''
    wrapProgram "$out/bin/firefox-devtools-mcp" \
      --prefix PATH : ${lib.makeBinPath [ bash geckodriver ]} \
      --set SE_OFFLINE true \
      --add-flags ${lib.escapeShellArg "--firefox-path ${lib.getExe firefox} --headless --viewport 1280x720 --tool-preset developer"}
  '';

  meta = {
    description = "Firefox DevTools MCP with a headless development session";
    homepage = "https://github.com/mozilla/firefox-devtools-mcp";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "firefox-devtools-mcp";
    platforms = lib.platforms.linux;
  };
})
