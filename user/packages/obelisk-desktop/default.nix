{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  asar,
  autoPatchelfHook,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  electron_43,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "obelisk-desktop";
  version = "0.2.5";

  src = fetchurl {
    url = "https://github.com/tommy0103/obelisk/releases/download/v${finalAttrs.version}/Obelisk-${finalAttrs.version}-linux-amd64.deb";
    hash = "sha256-uxp7hb7K0Xo3E46skeAgLpa86fPTSPH/775HSP7xFCI=";
  };

  strictDeps = true;
  nativeBuildInputs = [
    dpkg
    asar
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];
  buildInputs = [ stdenv.cc.cc.lib ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/obelisk" "$out/share"
    asar extract opt/Obelisk/resources/app.asar "$out/lib/obelisk"

    # With Nix's Electron, resourcesPath points at Electron's own resources.
    # The app also looks for its schema next to the main entry point.
    cp opt/Obelisk/resources/scripts/schema.sql "$out/lib/obelisk/out/main/schema.sql"

    # Keep only the native addons for the supported Linux/glibc platform.
    find "$out/lib/obelisk/node_modules/better-sqlite3/prebuilds" \
      -type f ! -name linux-x64.node -delete
    rm -r "$out/lib/obelisk/node_modules/@parcel/watcher-linux-x64-musl"

    cp -r usr/share/icons "$out/share/"
    makeWrapper ${lib.getExe electron_43} "$out/bin/obelisk-desktop" \
      --add-flags "$out/lib/obelisk" \
      --add-flags "--class=obelisk" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=wayland --enable-wayland-ime=true --wayland-text-input-version=3}}"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "obelisk";
      desktopName = "Obelisk";
      comment = finalAttrs.meta.description;
      exec = "obelisk-desktop";
      icon = "obelisk";
      categories = [ "Development" ];
      startupWMClass = "obelisk";
    })
  ];

  meta = {
    description = "Browse coding-agent sessions, memories, and usage statistics";
    homepage = "https://github.com/tommy0103/obelisk";
    changelog = "https://github.com/tommy0103/obelisk/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "obelisk-desktop";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
