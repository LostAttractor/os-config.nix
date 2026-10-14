{
  lib,
  stdenvNoCC,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  clang,
  glibc,
  linuxHeaders,
  makeWrapper,
  symlinkJoin,
  zlib,
  zstd,
  ncurses,
  libxml2_13,
  libuuid,
  curl,
  sqlite,
}:

let
  version = "6.3.3";
  platforms = {
    x86_64-linux = {
      platform = "ubuntu2404";
      suffix = "ubuntu24.04";
      hash = "sha256-2oJypf3czWWxUp7Q5S4EUm4urdQjfVjWIg7+uXPGzRk=";
    };
    aarch64-linux = {
      platform = "ubuntu2404-aarch64";
      suffix = "ubuntu24.04-aarch64";
      hash = "sha256-RxJjlUKWU/p2jTcGVYduwbaPapXHiE9eTxeXABQcm38=";
    };
  };
  platform = platforms.${stdenvNoCC.hostPlatform.system};
  unwrapped = stdenvNoCC.mkDerivation {
    pname = "codexbar-swift-toolchain";
    inherit version;

    src = fetchurl {
      url = "https://download.swift.org/swift-${version}-release/${platform.platform}/swift-${version}-RELEASE/swift-${version}-RELEASE-${platform.suffix}.tar.gz";
      inherit (platform) hash;
    };

    nativeBuildInputs = [ autoPatchelfHook ];
    buildInputs = [
      stdenv.cc.cc.lib
      zlib
      zstd
      ncurses
      libxml2_13
      libuuid
      curl
      sqlite
    ];

    installPhase = ''
      runHook preInstall
      mv usr "$out"
      # Only the compiler and SwiftPM are needed; LLDB depends on Ubuntu's libedit ABI.
      rm -rf "$out"/bin/lldb* "$out"/lib/liblldb* "$out"/lib/python* "$out"/local/lib/python*
      runHook postInstall
    '';

    dontStrip = true;
    doInstallCheck = true;
    installCheckPhase = ''
      "$out/bin/swift" --version
    '';

    meta = {
      description = "Pinned Swift toolchain for building CodexBar (requires Swift 6.2+)";
      homepage = "https://www.swift.org";
      license = lib.licenses.asl20;
      platforms = builtins.attrNames platforms;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  };
in
symlinkJoin {
  name = "codexbar-swift-${version}";
  inherit (unwrapped) version meta;
  paths = [ unwrapped ];
  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    # Share the toolchain layout with the SDK; SwiftPM also finds its test
    # helpers and libIndexStore relative to this wrapped compiler.
    mkdir "$out/usr"
    ln -s ${lib.getDev glibc}/include "$out/usr/include"
    ln -s "$out/lib" "$out/usr/lib"
    # Let clangStdenv provide the C/C++ compiler instead of the bundled Clang.
    rm "$out/bin/swiftc" "$out"/bin/clang*
    makeWrapper ${unwrapped}/bin/swiftc "$out/bin/swiftc" \
      --run 'if [[ "''${1-}" == -modulewrap ]]; then exec ${unwrapped}/bin/swiftc "$@"; fi' \
      --add-flags "-sdk $out -tools-directory ${clang}/bin -use-ld=${unwrapped}/bin/ld.lld" \
      --add-flags "-Xcc -isystem -Xcc ${linuxHeaders}/include -Xcc -isystem -Xcc ${lib.getDev sqlite}/include"
  '';
  passthru = { inherit unwrapped; };
}
