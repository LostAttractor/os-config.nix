{ inputs, lib, pkgs, ... }:
{
  xdg.configFile."systemd/user/app-ghostty-surface-transient-.scope.d/oom.conf".text = ''
    [Scope]
    OOMPolicy=continue
  '';

  home.packages = with pkgs; [
    # Terminal
    blackbox-terminal
    (inputs.ghostty.packages.${stdenv.hostPlatform.system}.default) # nightly/tip; includes GTK fractional scaling
    ptyxis
    warp-terminal
    # Web Browser
    google-chrome
    brave
    # Social Apps
    qq
    wechat
    discord
    dissent
    polari
    fractal
    # Password Manager
    bitwarden-cli
    # Music
    gapless
    amberol
    ncmpcpp
    ncspot
    go-musicfox
    # RSS
    newsflash
    himalaya
    # Media
    komikku
    shortwave
    vlc
    (mpv.override { mpv-unwrapped = mpv-unwrapped.override { cddaSupport = true; }; })
    # AI
    (callPackage ./codex { })
    claude-code
    opencode
    (inputs.llm-agents.packages.${stdenv.hostPlatform.system}.opencode2)
    (callPackage ./codexbar { })
    (callPackage ./codexbar/cookie-importer.nix { })
    # Writing Tools
    rnote
    papers
    # Office Toolkits
    wpsoffice-cn
    # File Searching
    fsearch
    # Remote Desktop
    remmina
    moonlight-qt
    rustdesk
    # Virt Manager
    virt-manager
    looking-glass-client
    # Radio
    gqrx
    # CAD
    kicad
    easyeda2kicad
    # Screenkey
    showmethekey
    # Uxplay
    uxplay
    # Backup
    pika-backup
    # Screenshot
    flameshot
    # Gnome Cicle Apps
    metadata-cleaner
    gnome-decoder
    video-trimmer
    raider
    dialect
    eyedropper
    collision
    # Dconf
    dconf-editor
    # Others
    deskflow
    uxplay
    cameractrls-gtk4
    roomeqwizard
    (callPackage ./tiny4linux {})
    ] ++ lib.optionals stdenv.hostPlatform.isx86_64 [
      # Parsec declares all Linux platforms but ships only an x86_64 binary.
      parsec-bin
      (callPackage ./obelisk-desktop { })
      umu-launcher
      protonplus
      osu-lazer-bin
      lunar-client
      (inputs.nixos-xivlauncher-rb.packages.${stdenv.hostPlatform.system}.default.override { useGameMode = true; })
      lutris
      bottles
    ] ++ (with (import inputs.nixpkgs-stable {
      # https://discourse.nixos.org/t/how-do-i-configure-multiple-nixpkgss-in-flakes/59581/2
      inherit (stdenv.hostPlatform) system;
      inherit (pkgs) config;
    }); [ # Massively builds
    # Electron
    element-desktop
    signal-desktop
    bitwarden-desktop
    github-desktop
    # Qt
    telegram-desktop
    # Kdenlive
    kdePackages.kdenlive
    frei0r
    mediainfo
    # Browser
    chromium
    thunderbird
    # IDE
    lapce
    zed-editor
    # Other
    libreoffice
  ])
  |> lib.filter (lib.meta.availableOn stdenv.hostPlatform);
}
