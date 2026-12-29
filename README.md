# Pebrel Linux packages

| Distribution | Installation | Architecture |
| --- | --- | --- |
| [Arch Linux](arch/README.md) | [pacman package](https://github.com/Kuddev/pebrel-packages/releases/tag/arch-2.7.2-1) or `makepkg -si` from the recipe | x86_64 |
| [Nix / NixOS](nix/README.md) | `nix profile add 'github:Kuddev/pebrel-packages?dir=nix#pebrel'` | x86_64-linux |
| Fedora 44 | Local RPM, see below | x86_64 |

[Download the Fedora x86_64 RPM](https://github.com/Kuddev/pebrel-packages/releases/download/fedora-2.7.2-1/Pebrel-v2.7.2-linux-x64-preview.rpm) · [Checksums](https://github.com/Kuddev/pebrel-packages/releases/download/fedora-2.7.2-1/SHA256SUMS) · [Upstream releases](https://github.com/Kuddev/pebrel/releases)

The 2.7.2 companion package contains the unchanged `pebrel` and `pebrel-hook` binaries from the [official release](https://github.com/Kuddev/pebrel/releases/tag/v2.7.2). It is an unsigned local RPM, not a subscription to a software repository. It is **not** a new application version. The original release assets have not changed.

## Fedora 44 x86_64

Download the RPM above, then run in its directory:

```sh
echo 'b228f00efa6ae5d0f2000d947120159de17c5f3529e019fb774a61286cc0e2c2  Pebrel-v2.7.2-linux-x64-preview.rpm' | sha256sum -c - &&
  sudo dnf install ./Pebrel-v2.7.2-linux-x64-preview.rpm
pebrel --version
```

Remove with `sudo dnf remove pebrel`. Future upstream stable releases from 2.7.3 [require the RPM in their own manifest](https://github.com/Kuddev/pebrel/pull/1414). Download a newer RPM and install it the same way.

- [Packaging recipe and executable verification](https://github.com/Kuddev/pebrel/actions/runs/52247683506): DNF installation, reinstallation and removal, Zsh path, CLI, runtime helper and byte-for-byte checks.
- [Fedora X11 acceptance](https://github.com/Kuddev/pebrel/actions/runs/52248377760): 9 passed, SSH loop skipped. Only Fedora 44 x86_64 was tested.
- [Corresponding application source](https://github.com/Kuddev/pebrel/tree/v2.7.2) · [License](https://github.com/Kuddev/pebrel/blob/v2.7.2/LICENSE) · [Packaging source](https://github.com/Kuddev/pebrel/tree/29104fd8b518974d389761dc7af78471f8210be6/packaging/linux)

## 中文

这是为 Fedora 44 x86_64 提供的 2.7.2 补充包，无需手动编译。主程序和 Hook 与原版一致。包未签名，请先用上方命令核对文件再安装。它不会订阅软件源。卸载命令为 `sudo dnf remove pebrel`。后续版本请从 [Pebrel 正式发布页](https://github.com/Kuddev/pebrel/releases) 获取。
