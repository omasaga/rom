# Omamobile for the Solana Saga

A GitHub workflow that builds [Omamobile](https://github.com/omamobile/omamobile)
(Omarchy on a phone) for the Solana Saga, `ingot`: the boot image and the root
image. It is a community build, not an Omamobile release.

**Nothing built here has been checked on a phone unless its release says so.
Installing it erases the phone, and there is no installer for it yet.**

## What it builds from

- [injinj/omamobile, branch `ingot`](https://github.com/injinj/omamobile/tree/ingot):
  Omamobile's `main` with the Saga's open pull requests merged.
- [injinj/linux-omamobile, branch `ingot`](https://github.com/injinj/linux-omamobile/tree/ingot):
  the kernel, with the Saga's device tree and drivers.
- Omamobile's published packages. Mesa, libcamera, hexagonrpc, qrtr, rmtfs,
  tqftpserv and the device package are built here, with the Saga's changes,
  and Hyprland, whose published build needs a library that Arch Linux ARM has
  since replaced ([#1739](https://github.com/omamobile/omamobile/issues/1739)),
  and johannSo's ModemManager package, with upstream fixes for mobile data
  ([#931](https://github.com/omamobile/omamobile/pull/931)).

## Running it

Actions, ROM, Run workflow, or:

    gh workflow run rom.yml -R omasaga/rom

The result is the `rom` artifact, kept 14 days:

| File | What it is |
| --- | --- |
| `boot-chain.img` | the boot image: a chain-loader holding the kernel, device tree and initramfs |
| `omamobile-rootfs-ingot-*.img.zst` | the root image, ext4, for `userdata` |
| `omamobile-rootfs-ingot-*.MANIFEST` | its packages and versions |
| `SOURCES` | the commits it was built from |
| `kernel.config` | the kernel's configuration |
| `SHA256SUMS` | checksums |

With `-f release=true` it also makes a draft release, with the root image in
parts, since a release file may hold at most 2 GiB. Only people who can write to
this repository see a draft
until it is published.

The same build on your own computer, with Docker:

    scripts/build-boot      # x86_64
    scripts/build-rootfs    # aarch64, or x86_64 with qemu-user (hours)

## What is not in it

- **The phone's firmware.** OSOM's files for the modem, the GPU, Wi-Fi,
  Bluetooth, sound and the sensors can't be given out. An owner reads them
  from their own phone or OSOM's factory package with
  `tools/extract-vendor-firmware -d ingot`
  ([FIRMWARE.md](https://github.com/injinj/omamobile/blob/ingot/device/ingot/FIRMWARE.md)).
- **SSH keys, a user or a password.** The boot image has no SSH key either, so
  its rescue shell lets nobody in.
- **Updates.** The image takes Omamobile's packages from a copy inside itself,
  signed with a key made for that one build.

## Before you try to install

Read the
[port's notes](https://github.com/injinj/omamobile/blob/ingot/device/ingot/NOTES.md)
first. The image expects slot B, with stock Android left on slot A. Changing
the active slot once stopped part way on a Saga and damaged its partition
table, so don't do it without a way to recover. `fastboot boot boot-chain.img`
starts the boot image from memory and writes no boot partition.

The scripts are under the MIT licence; what they build keeps its own.
