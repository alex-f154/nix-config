# Claude Desktop (Linux beta), repackaged from Anthropic's official .deb.
# Not in nixpkgs or Flathub. To update: take Version/SHA256 from
# https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-atk,
  cups,
  gtk3,
  libdrm,
  libgbm,
  libnotify,
  libsecret,
  libuuid,
  libxkbcommon,
  libGL,
  nss,
  nspr,
  pipewire,
  systemd,
  xdg-utils,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxtst,
  libxcb,
  libxshmfence,
  libappindicator-gtk3,
  libseccomp,
  libcap_ng,
}:

stdenv.mkDerivation rec {
  pname = "claude-desktop";
  version = "19.9903.1"; # bump together with hash

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
    sha256 = "8b615bee7356063648abccaf8e8213bfd0bea095f57fb25415d0ab207a333ae3"; # from the apt Packages index
  };

  nativeBuildInputs = [
    dpkg              # unpacks the .deb
    autoPatchelfHook  # points the bundled ELF files at Nix store libraries
    makeWrapper       # wraps the launcher with runtime paths
    wrapGAppsHook3    # GTK settings, icons, file dialogs
  ];

  # libraries the Electron binary and native modules link against
  buildInputs = [
    alsa-lib
    at-spi2-atk
    cups
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret             # sign-in stored in KDE Wallet via Secret Service
    libuuid
    libxkbcommon
    nss
    nspr
    pipewire              # screen sharing on Wayland
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxtst
    libxcb
    libxshmfence
    libseccomp            # bundled virtiofsd (Cowork VM)
    libcap_ng             # bundled virtiofsd (Cowork VM)
  ];

  # libraries loaded at runtime via dlopen (not visible to autoPatchelf)
  runtimeLibs = [
    libGL
    systemd               # libudev
    libappindicator-gtk3  # tray icon
  ];

  # the bundled Chromium sandbox helper needs setuid, which Nix can't give; Electron
  # falls back to the user-namespace sandbox instead
  dontWrapGApps = true; # we wrap ourselves below, together with makeWrapper

  # plain tar extract: dpkg-deb -x fails on the setuid bit of chrome-sandbox
  unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin
    cp -r usr/lib/claude-desktop $out/lib/
    cp -r usr/share $out/share
    rm $out/lib/claude-desktop/chrome-sandbox  # setuid helper, unusable on NixOS

    makeWrapper $out/lib/claude-desktop/claude-desktop $out/bin/claude-desktop \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"

    # desktop entry calls "claude-desktop" from PATH, which is our wrapper
    runHook postInstall
  '';

  meta = {
    description = "Claude desktop app (official Linux beta, repackaged .deb)";
    homepage = "https://claude.ai/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "claude-desktop";
  };
}
