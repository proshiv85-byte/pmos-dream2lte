#!/bin/sh
# Files that are not in this repo because they can't be redistributed:
# - the Samsung firmware of firmware-samsung-dream2lte, copied from a phone
#   that runs ARMtix or postmarketOS with it installed (PH, default
#   root@172.16.42.1; it reads /usr/lib/firmware)
# - dt.img of linux-samsung-dream2lte: the Samsung DTBH image S-Boot wants,
#   extracted from the phone's own boot.img by the mainline repo
#   (tools/extract-dtbh.py, backup/dt-4.4.img; DTIMG to override)
set -e
H=$(cd "$(dirname "$0")/.." && pwd)
PH=${PH:-root@172.16.42.1}
DTIMG=${DTIMG:-$HOME/work/mainline-dream2lte/backup/dt-4.4.img}
F=$H/pmaports/device/testing/firmware-samsung-dream2lte
BLOBS="calliope_sram.bin calliope_dram.bin calliope_iva.bin s5p-mfc-v11.fw
	exynos8895_acpm_dvfs.fw brcm/brcmfmac4361-pcie.bin
	brcm/brcmfmac4361-pcie.txt brcm/brcmfmac4361-pcie.clm_blob
	brcm/BCM4347B0.hcd"
mkdir -p "$F/brcm"
ssh "$PH" "cd /usr/lib/firmware && tar -cf - $(echo $BLOBS)" | tar -xf - -C "$F"
echo "firmware -> $F"
cp "$DTIMG" "$H/pmaports/device/testing/linux-samsung-dream2lte/dt.img"
echo "dt.img <- $DTIMG"
