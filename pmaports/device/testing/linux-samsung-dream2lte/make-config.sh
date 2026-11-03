#!/bin/sh
# Regenerate config-samsung-dream2lte.aarch64: arm64 defconfig +
# dream2lte-mainline's config/dream2lte.fragment + pmos.fragment.
# Usage: ./make-config.sh [path to dream2lte-mainline]
set -e
cd "$(dirname "$0")"
D2L=$(realpath "${1:-$HOME/work/mainline-dream2lte}")
O=$(mktemp -d)
M="make -s -C $D2L/linux O=$O ARCH=arm64 LLVM=1"
$M defconfig
"$D2L"/linux/scripts/kconfig/merge_config.sh -m -O "$O" "$O"/.config \
	"$D2L"/config/dream2lte.fragment "$PWD"/pmos.fragment >/dev/null
$M olddefconfig
cp "$O"/.config config-samsung-dream2lte.aarch64
rm -rf "$O"
echo "config-samsung-dream2lte.aarch64 updated"
