# Pebrel for Nix

This standalone flake packages the [Pebrel 2.7.2 Linux preview](https://github.com/Kuddev/pebrel/releases/tag/v2.7.2) for `x86_64-linux`. Enable the Nix features `nix-command` and `flakes`. Both `pebrel` and the default package provide the same release.

## Run or install

```sh
nix run 'github:Kuddev/pebrel-packages?dir=nix#pebrel' -- --version
nix run 'github:Kuddev/pebrel-packages?dir=nix#pebrel'
nix profile install 'github:Kuddev/pebrel-packages?dir=nix#pebrel'
```

The graphical application needs a desktop session and working graphics drivers. The profile includes the Pebrel Preview desktop entry, icon, AppStream metadata, shell completions and the adjacent `pebrel-hook` executable.

## Package and checks

Nix fetches `Pebrel-v2.7.2-linux-x64-preview.deb` and checks its SHA-256 against the release digest `b23add4f4bdf5d4726facdd96298984ebafc29e1a07f39010668fd0b3ee4d2fc`. The flake uses `nixos-unstable` for runtime libraries, patches the ELF binaries and sets the GStreamer plugin path for Pebrel. It requires no unfree setting.

From the repository root, build the local flake and check its version with

```sh
nix build --no-write-lock-file ./nix#pebrel
./result/bin/pebrel --version
```

The build checks the hook's shared libraries and validates the desktop file. CI builds the isolated `nix/` directory in the official `nixos/nix` container on an Ubuntu x86_64 runner. It checks the version, hook permissions, desktop launcher, icon and metadata without opening a window.
