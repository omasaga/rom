# SPDX-License-Identifier: MIT
# Sourced by the other scripts: where things are.
set -euo pipefail
TOP=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
WORK=${WORK:-$TOP/work}
OMAMOBILE_REPO=${OMAMOBILE_REPO:-https://github.com/injinj/omamobile}
OMAMOBILE_REF=${OMAMOBILE_REF:-ingot}
KERNEL_REPO=${KERNEL_REPO:-https://github.com/injinj/linux-omamobile}
KERNEL_REF=${KERNEL_REF:-ingot}
SRC=$WORK/omamobile KERNEL=$WORK/linux-omamobile OUT=$WORK/out-ingot
TOOLCHAIN=${OMAMOBILE_TOOLCHAIN:-${XDG_CACHE_HOME:-$HOME/.cache}/omamobile/toolchain}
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
