# Pebrel 2.7.2 for Arch Linux x86_64

`pebrel-bin` packages the [official Linux Preview](https://github.com/Kuddev/pebrel/releases/tag/v2.7.2) with both executables unchanged.

Download the `pebrel-bin-2.7.2-1-x86_64` artifact from a successful **Arch Linux x86_64** Actions run. Unzip it and run these commands in the extracted directory.

```sh
sha256sum -c SHA256SUMS &&
  sudo pacman -U ./pebrel-bin-2.7.2-1-x86_64.pkg.tar.zst
pebrel --version
```

To build and install locally with `base-devel` installed, review `arch/PKGBUILD` and run `makepkg -si` as a regular user in `arch/`.

Launch with `pebrel`. Remove with `sudo pacman -R pebrel-bin`.
