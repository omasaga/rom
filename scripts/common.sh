# SPDX-License-Identifier: MIT
# Sourced by the other scripts: where things are.
set -euo pipefail
TOP=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK=${WORK:-$TOP/work}
# The phone: ingot, the Solana Saga, or dodge, the OnePlus 13
DEVICE=${DEVICE:-ingot}
OMAMOBILE_REPO=${OMAMOBILE_REPO:-https://github.com/injinj/omamobile}
OMAMOBILE_REF=${OMAMOBILE_REF:-$DEVICE}
KERNEL_REPO=${KERNEL_REPO:-https://github.com/injinj/linux-omamobile}
KERNEL_REF=${KERNEL_REF:-$DEVICE}
SRC=$WORK/omamobile KERNEL=$WORK/linux-omamobile OUT=$WORK/out-$DEVICE
TOOLCHAIN=${OMAMOBILE_TOOLCHAIN:-${XDG_CACHE_HOME:-$HOME/.cache}/omamobile/toolchain}
# FRAGMENTS: kernel options besides omamobile.config and the device's own, in
# the kernel tree. PACKAGES: built here. PUBLISHED_OUT: Omamobile's packages
# left out of the image, so that Arch Linux ARM's go in.
FRAGMENTS=() PUBLISHED_OUT=()
case $DEVICE in
  ingot)
    DTB=qcom/sm8475-osom-ingot.dtb MEMORY=memory.dts
    # Hyprland for hyprgraphics 0.9 (omamobile/omamobile#1739); the rest for the Saga
    PACKAGES=(hyprland mesa libcamera hexagonrpc qrtr rmtfs tqftpserv modemmanager omamobile-device-ingot) ;;
  dodge)
    DTB=qcom/sm8750-oneplus-dodge.dtb MEMORY=memory-dodge.dts
    FRAGMENTS=(arch/arm64/configs/sm8750.config)
    PACKAGES=(hyprland omamobile-device-dodge)
    # Mesa 26.2.4 doesn't know the OnePlus 13's GPU; Arch's 26.3.3 does
    PUBLISHED_OUT=(mesa vulkan-panfrost vulkan-mesa-implicit-layers) ;;
  *) echo "DEVICE is ingot or dodge, not '$DEVICE'" >&2; exit 1 ;;
esac
say() { printf '\e[1m==> %s\e[0m\n' "$*"; }
die() { printf '\e[31merror:\e[0m %s\n' "$*" >&2; exit 1; }

# get_source URL REF DIR: one commit of a branch, a tag or a full commit id
get_source() {
  mkdir -p "$3"
  git -C "$3" rev-parse --git-dir >/dev/null 2>&1 && [[ -e $3/.git ]] || git init -q "$3"
  git -C "$3" fetch -q --depth 1 "$1" "$2"
  git -C "$3" checkout -q --detach FETCH_HEAD
  say "$1 $2: $(git -C "$3" rev-parse HEAD)"
}
