{
  lib,
  clangStdenv,
  gcc,
  callPackage,
  fetchFromGitHub,
  jq,
  autoPatchelfHook,
  curl,
  sqlite,
}:

let
  swift = callPackage ./swift-toolchain.nix { };
  dependencies = import ./dependencies.nix { inherit fetchFromGitHub; };
in
clangStdenv.mkDerivation (finalAttrs: {
  pname = "codexbar-cli";
  version = "0.64.1";

  src = fetchFromGitHub {
    owner = "steipete";
    repo = "CodexBar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9wSw/39wjS+n34jXePj+6kMSu6LdujzYLf3FXQEQQxo=";
  };

  patches = [ ./path-lookup.patch ];

  nativeBuildInputs = [
    swift
    jq
    autoPatchelfHook
  ];
  buildInputs = [
    curl
    sqlite
    gcc.cc.lib
  ];

  env = {
    SWIFT_EXEC = "${swift}/bin/swiftc";
    SWIFTCI_USE_LOCAL_DEPS = "1";
  };

  configurePhase = ''
    runHook preConfigure
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME" Vendor
    # Use exactly the Linux dependencies from Package.resolved, offline.
    ${lib.concatMapAttrsStringSep "\n" (name: source: ''
      jq -e '.pins[] | select(.identity == "${name}") | .state.revision == "${source.rev}"' Package.resolved
      cp -R ${source} Vendor/${name}
      chmod -R u+w Vendor/${name}
      sed -i -E 's@\.package\(url: "https://github.com/${source.owner}/${source.repo}(\.git)?", (from|revision): "[^"]+"\)@.package(path: "Vendor/${name}")@' Package.swift
    '') dependencies}
    # Drop macOS-only packages and documentation plugins.
    sed -i '/\.package(url:.*\(Sparkle\|KeyboardShortcuts\|Vortex\)/d' Package.swift
    sed -i '/swift-docc-plugin/d' Vendor/*/Package*.swift
    rm Package.resolved
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild
    swift build -c release --product CodexBarCLI --static-swift-stdlib -j 4
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    export CI=1 SHELL=${clangStdenv.shell}
    # Test executables run before autoPatchelf fixes the installed CLI's RPATH.
    export LD_LIBRARY_PATH=${lib.makeLibraryPath finalAttrs.buildInputs}
    # Upstream's test hooks are available only in debug builds.
    swift test --filter TTYCommandLookupTests -j 4
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 .build/release/CodexBarCLI "$out/bin/CodexBarCLI"
    ln -s CodexBarCLI "$out/bin/codexbar"
    echo "${finalAttrs.version}" > "$out/bin/VERSION"
    cp -R .build/release/CodexBar_CodexBarCore.resources "$out/bin/CodexBar_CodexBarCore.bundle"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    "$out/bin/codexbar" --version | grep -Fx "CodexBar ${finalAttrs.version}"
    CODEXBAR_RESOURCE_SMOKE=1 "$out/bin/codexbar" | grep -Fx CODEXBAR_RESOURCE_SMOKE_OK
    "$out/bin/codexbar" --help > /dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "CLI tool to track AI provider usage limits";
    homepage = "https://github.com/steipete/CodexBar";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "codexbar";
  };
})
