#!/bin/sh
# Build a TWRP-flashable postmarketOS zip from the last
# "./pmb.sh -c $PWD/cfg/release.cfg install":
#
#   tools/make-twrp-zip.sh
#
# The zip holds the rootfs image (xz), the boot image, a static busybox
# (Alpine's busybox-static) and the installer (tools/twrp/update-binary).
# No Samsung firmware: the device package copies it from the phone at first
# boot. Refuses to run if the image has the firmware or an SSH key in it.
#
# Output: out/postmarketOS-dream2lte-<date>.zip
set -e
H=$(cd "$(dirname "$0")/.." && pwd)
cd "$H"
DATE=$(date +%Y%m%d)
OUT=$H/out/postmarketOS-dream2lte-$DATE.zip
S=$H/out/twrp-zip
R=$H/work/chroot_rootfs_samsung-dream2lte
IMG=$H/work/chroot_native/home/pmos/rootfs/samsung-dream2lte.img
BOOTIMG=$R/boot/boot.img
[ -f "$IMG" ] && [ -f "$BOOTIMG" ] || { echo "no image: run ./pmb.sh -c \$PWD/cfg/release.cfg install first" >&2; exit 1; }

echo ">> checks"
for f in brcm/brcmfmac4361-pcie.bin calliope_sram.bin s5p-mfc-v11.fw exynos8895_acpm_dvfs.fw; do
	[ ! -e "$R/usr/lib/firmware/$f" ] || { echo "the image contains Samsung firmware ($f)" >&2; exit 1; }
done
if ls "$R"/home/*/.ssh/authorized_keys >/dev/null 2>&1; then
	echo "the image contains an SSH key (build with cfg/release.cfg)" >&2; exit 1
fi
KVER=$(ls "$R/usr/lib/modules" | head -1)

echo ">> busybox"
./pmb.sh chroot -b aarch64 -- apk add -q busybox-static >/dev/null
BB=$H/work/chroot_buildroot_aarch64/bin/busybox.static
[ -f "$BB" ] || { echo "no busybox.static in the aarch64 chroot" >&2; exit 1; }

rm -rf "$S"; mkdir -p "$S/META-INF/com/google/android" "$S/pmos"
P=$S/pmos
cp tools/twrp/update-binary "$S/META-INF/com/google/android/update-binary"
echo "# dummy - the installer is update-binary" > "$S/META-INF/com/google/android/updater-script"
cp "$BB" "$P/busybox"
cp "$BOOTIMG" "$P/boot.img"
echo ">> rootfs image (xz)"
xz -T0 -6 -c "$IMG" > "$P/rootfs.img.xz"
printf 'BUILD_DATE=%s\nKERNEL_VERSION="%s"\nIMAGE_BYTES=%s\n' \
	"$DATE" "$KVER" "$(stat -c %s "$IMG")" > "$P/build-info"
{
	(cd "$P" && sha256sum boot.img rootfs.img.xz)
	echo "$(sha256sum < "$IMG" | cut -d' ' -f1)  rootfs.img"
} > "$P/sha256sums"
cat "$P/sha256sums"

echo ">> zip"
rm -f "$OUT"
(cd "$S" && zip -r -0 -q "$OUT" META-INF pmos)
ls -la "$OUT"
(cd "$(dirname "$OUT")" && sha256sum "$(basename "$OUT")") | tee "$OUT.sha256"
