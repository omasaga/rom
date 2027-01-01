# Omamobile for the Solana Saga and the OnePlus 13

A GitHub workflow that builds [Omamobile](https://github.com/omamobile/omamobile)
(Omarchy on a phone) for two phones, the Solana Saga (`ingot`) and the OnePlus 13
(`dodge`): the boot image and the root image. They are community builds, not
Omamobile releases.

**Nothing built here has been checked on a phone unless its release says so.
Installing it erases the phone, and there is no installer for it yet.**

## What the Saga's is built from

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

## What the OnePlus 13's is built from

- [injinj/omamobile, branch `dodge`](https://github.com/injinj/omamobile/tree/dodge):
  Omamobile's `main` with a device package that sets up sound, rotation,
  touch, a docked mode, suspend and a clean power-off when the battery is empty.
- [injinj/linux-omamobile, branch `dodge`](https://github.com/injinj/linux-omamobile/tree/dodge):
  Martin Lund's kernel for the phone, with the battery's charging state
  corrected, a monitor with sound over USB-C, and USB-C headphones.
- Omamobile's published packages. Hyprland and the device package are built
  here. Mesa comes from Arch Linux ARM: Omamobile's 26.2.4 doesn't know this
  phone's GPU.

**It is for the 16 GB OnePlus 13 only.** The boot image holds that phone's memory map
([dts/memory-dodge.dts](dts/memory-dodge.dts)) and stops at the first stage on
one with another amount of memory.

## Running it

Actions, ROM, Run workflow, or:

    gh workflow run rom.yml -R omasaga/rom                    # the Saga
    gh workflow run rom.yml -R omasaga/rom -f device=dodge    # the OnePlus 13

The result is the `rom` artifact, kept 14 days:

| File | What it is |
| --- | --- |
| `boot-chain.img` | the boot image: a chain-loader holding the kernel, device tree and initramfs |
| `omamobile-rootfs-<phone>-*.img.zst` | the root image, ext4, for `userdata` |
| `omamobile-rootfs-<phone>-*.MANIFEST` | its packages and versions |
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

Set `DEVICE=dodge` for both to build for the OnePlus 13.

## What is not in it

- **The phone's firmware.** On the Saga, OSOM's files for the modem, the GPU, Wi-Fi,
  Bluetooth, sound and the sensors can't be given out. An owner reads them
  from their own phone or OSOM's factory package with
  `tools/extract-vendor-firmware -d ingot`
  ([FIRMWARE.md](https://github.com/injinj/omamobile/blob/ingot/device/ingot/FIRMWARE.md)).
  On the OnePlus 13 the same kinds of files go to
  `/usr/lib/firmware/qcom/sm8750/OnePlus` and `/usr/lib/firmware/ath12k`. An
  owner copies them from their own phone; there is no tool or guide for that
  yet. The amplifier settings and sensor files are read from the phone when
  the image first starts.
- **SSH keys, a user or a password.** The boot image has no SSH key either, so
  its rescue shell lets nobody in.
- **Updates.** The image takes Omamobile's packages from a copy inside itself,
  signed with a key made for that one build.

## Before you try to install

On the OnePlus 13, never use `fastboot set_active`: it stopped part way on this
phone and left neither slot starting. Slot B's own firmware must also match
slot A's, or rollback protection can brick the phone for good:
[BRINGUP-M1.md](https://github.com/injinj/omamobile/blob/dodge/device/dodge/BRINGUP-M1.md)
says how that was done on one. The rest of this section is about the Saga.

Read the
[port's notes](https://github.com/injinj/omamobile/blob/ingot/device/ingot/NOTES.md)
first. The image expects slot B, with stock Android left on slot A. Changing
the active slot once stopped part way on a Saga and damaged its partition
table, so don't do it without a way to recover. `fastboot boot boot-chain.img`
starts the boot image from memory and writes no boot partition.

The scripts are under the MIT licence; what they build keeps its own.
