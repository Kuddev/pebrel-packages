{
  description = "Pebrel Linux preview binary for x86_64";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      inherit (pkgs) lib;

      runtimeLibs = with pkgs; [
        stdenv.cc.cc.lib
        alsa-lib
        dbus
        fontconfig
        freetype
        glib
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        libGL
        libgit2
        libx11
        libxcb
        libxcursor
        libxext
        libxfixes
        libxi
        libxkbcommon
        libxrandr
        libxrender
        openssl
        sqlite
        udev
        vulkan-loader
        wayland
        zlib
        zstd
      ];

      mediaPlugins = with pkgs.gst_all_1; [
        gstreamer
        gst-plugins-base
        gst-plugins-good
        gst-libav
      ];

      pebrel = pkgs.stdenv.mkDerivation rec {
        pname = "pebrel";
        version = "2.7.2";

        src = pkgs.fetchurl {
          url = "https://github.com/Kuddev/pebrel/releases/download/v${version}/Pebrel-v${version}-linux-x64-preview.deb";
          hash = "sha256-sjrdT0vfXUcm+s3ZYpiYTrr8KeGgfzkBBmj9Cz7k0vw=";
        };

        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          dpkg
          makeWrapper
        ];
        buildInputs = runtimeLibs;
        # Keep libraries opened via dlopen (including Wayland and Vulkan) in RUNPATH.
        runtimeDependencies = map lib.getLib runtimeLibs;

        dontUnpack = true;
        dontConfigure = true;
        dontBuild = true;
        dontStrip = true;

        installPhase = ''
          runHook preInstall
          dpkg-deb -x "$src" .
          mkdir -p "$out"
          cp -a usr/bin usr/share "$out/"
          mv "$out/share/zsh/vendor-completions" "$out/share/zsh/site-functions"

          # Pebrel looks for pebrel-hook next to its executable.
          wrapProgram "$out/bin/pebrel" \
            --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "${lib.makeSearchPath "lib/gstreamer-1.0" mediaPlugins}"
          runHook postInstall
        '';

        doInstallCheck = true;
        nativeInstallCheckInputs = [ pkgs.desktop-file-utils ];
        installCheckPhase = ''
          runHook preInstallCheck
          ${pkgs.stdenv.cc.bintools.dynamicLinker} --list "$out/bin/pebrel-hook"
          desktop-file-validate "$out/share/applications/io.github.kuddev.pebrel.desktop"
          runHook postInstallCheck
        '';

        meta = {
          description = "GPU-accelerated terminal emulator (Linux preview)";
          homepage = "https://github.com/Kuddev/pebrel";
          license = lib.licenses.gpl3Plus;
          mainProgram = "pebrel";
          platforms = [ system ];
        };
      };
    in
    {
      packages.${system} = {
        inherit pebrel;
        default = pebrel;
      };
    };
}
