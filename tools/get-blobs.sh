#!/bin/sh
# dt.img of linux-samsung-dream2lte, which is not in this repo: the Samsung
# DTBH image S-Boot wants, extracted from the phone's own boot.img by the
# mainline repo (tools/extract-dtbh.py, backup/dt-4.4.img; DTIMG to
# override).
#
# The Samsung firmware is not needed here: device-samsung-dream2lte copies
# it from the phone's VENDOR and RECOVERY partitions at first boot
# (dream2lte-firmware-import).
set -e
H=$(cd "$(dirname "$0")/.." && pwd)
DTIMG=${DTIMG:-$HOME/work/mainline-dream2lte/backup/dt-4.4.img}
cp "$DTIMG" "$H/pmaports/device/testing/linux-samsung-dream2lte/dt.img"
echo "dt.img <- $DTIMG"
