# Pebrel 2.7.2 for Arch Linux x86_64

`pebrel-bin` packages the [official Linux Preview](https://github.com/Kuddev/pebrel/releases/tag/v2.7.2) with both executables unchanged.

Download [the package](https://github.com/Kuddev/pebrel-packages/releases/download/arch-2.7.2-1/pebrel-bin-2.7.2-1-x86_64.pkg.tar.zst) and [SHA256SUMS](https://github.com/Kuddev/pebrel-packages/releases/download/arch-2.7.2-1/SHA256SUMS) into the same directory. This is an unsigned local package, not an AUR or package repository update. Review the [build and pacman checks](https://github.com/Kuddev/pebrel-packages/actions/runs/52430804322) and verify the checksum before installing. The [application source](https://github.com/Kuddev/pebrel/tree/v2.7.2) is released under GPL-3.0-or-later.

```sh
sha256sum -c SHA256SUMS &&
  sudo pacman -U ./pebrel-bin-2.7.2-1-x86_64.pkg.tar.zst
pebrel --version
```

To build and install locally with `base-devel` installed, review `arch/PKGBUILD` and run `makepkg -si` as a regular user in `arch/`.

Launch with `pebrel`. Remove with `sudo pacman -R pebrel-bin`.
