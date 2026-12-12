{ lib, stdenvNoCC, fetchurl }:
let
  hashes = {
    x86_64-linux = "sha256-jefQVE3v8vPNwKbbNW7e4nP+1Kc4xUunZ6010g33uJA=";
    aarch64-linux = "sha256-dV3RVWrGnIK5WbAl4xQRQN0VNfq48An3bvxpmRDgWvM=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "diffmantic";
  version = "0.17.0";

  src = fetchurl {
    url = "https://github.com/HarshK97/diffmantic/releases/download/v${finalAttrs.version}/diffmantic_${finalAttrs.version}_linux_${stdenvNoCC.hostPlatform.go.GOARCH}.tar.gz";
    hash = hashes.${stdenvNoCC.hostPlatform.system};
  };

  sourceRoot = ".";
  installPhase = ''
    runHook preInstall
    install -Dm755 diffm "$out/bin/diffm"
    install -Dm644 LICENSE "$out/share/licenses/diffmantic/LICENSE"
    runHook postInstall
  '';

  meta = {
    description = "Structural diff tool powered by Tree-sitter";
    homepage = "https://github.com/HarshK97/diffmantic";
    license = lib.licenses.mit;
    mainProgram = "diffm";
    platforms = builtins.attrNames hashes;
  };
})
