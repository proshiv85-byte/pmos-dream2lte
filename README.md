# postmarketOS for the Galaxy S8+ (dream2lte), mainline kernel

postmarketOS (Phosh, systemd edge) on the mainline kernel from
[dream2lte-mainline](https://github.com/proshiv85-byte/dream2lte-mainline).
pmOS lives on the SYSTEM partition (sda17); ARMtix stays on USERDATA (sda27).
Both boot from BOOT (sda7): flash the boot image of the system you want.

Works: display and touch, Phosh with GPU rendering, WiFi, Bluetooth, sound
(loudspeaker and headphones), USB networking and SSH, hardware video decoding
(also in Firefox). No calls or SMS.

## Layout

- `pmb.sh`: pmbootstrap in the `pmb-env` Docker image (see `Dockerfile`),
  work dir `work/`, config `cfg/`. The paths at its top (`H`, `K`) are this
  directory and the dream2lte-mainline checkout.
- `pmaports/`: the packages, symlinked into a pmaports clone by
  `tools/link-pmaports.sh`
  - `device/testing/device-samsung-dream2lte`: deviceinfo, ALSA UCM profile
    (Speaker / Headphones), Bluetooth address from EFS
  - `device/testing/linux-samsung-dream2lte`: the kernel. `/boot/vmlinuz` is
    the dream2lte boot shim carrying the LZ4-compressed Image and the DTB
    (S-Boot can't boot a mainline Image itself, and the Image alone doesn't
    fit the 40 MiB BOOT partition); `/boot/dt.img` is the Samsung DTBH image
    S-Boot wants. Config: `make-config.sh` (defconfig + the mainline repo's
    `config/dream2lte.fragment` + `pmos.fragment`)
  - `device/testing/firmware-samsung-dream2lte`: Samsung firmware (WiFi,
    Bluetooth, audio DSP, video decoder, CPU frequency). **Not
    redistributable**: only the APKBUILD is in this repo
  - `temp/mesa`: Alpine's Mesa with the Mali-G71 derivative fix (GTK4 and
    Firefox draw garbled without it); without NVK and rusticl, which are
    Rust and don't cross-build with pmbootstrap
  - `temp/ffmpeg7`: Alpine's FFmpeg 7.1 (the libavcodec Firefox ESR loads)
    with LibreELEC's v4l2-drmprime patches and a timestamp fix, so that
    Firefox decodes H.264/HEVC on the MFC
- `tools/get-blobs.sh`: copies the firmware and `dt.img` into the packages
- `src/`: pmbootstrap and pmaports clones (not in this repo)

## Setup

```sh
mkdir -p src
git clone https://gitlab.postmarketos.org/postmarketOS/pmbootstrap.git src/pmbootstrap
git clone https://gitlab.postmarketos.org/postmarketOS/pmaports.git src/pmaports
docker build -t pmb-env .
echo 8 > work/version   # after mkdir -p work
tools/link-pmaports.sh
PH=root@<phone> tools/get-blobs.sh
```

`cfg/pmbootstrap_v3.cfg` holds the settings (`pmbootstrap init` is not
needed); change `user`, `timezone` and the paths there.

## Build

`linux-src/` is the kernel branch exported without its top-level
`.gitignore` (pmbootstrap's `--src` copy skips everything that file lists,
and the kernel's lists `*.bc`, e.g. `kernel/time/timeconst.bc`):

```sh
rm -rf linux-src && mkdir linux-src
git -C ~/work/mainline-dream2lte/linux archive HEAD | tar -x -C linux-src
rm linux-src/.gitignore
```

```sh
./pmb.sh build --force --src=$PWD/linux-src linux-samsung-dream2lte
./pmb.sh build --arch aarch64 mesa ffmpeg7
./pmb.sh build device-samsung-dream2lte firmware-samsung-dream2lte
./pmb.sh chroot -r -- apk upgrade -a   # see below
./pmb.sh install --password <pw>
```

`install` reuses the rootfs chroot of an earlier install without upgrading
everything in it; packages from different repo states can break (a
NetworkManager core and WiFi plugin from different builds crashed on every
WiFi connect). Upgrade it first, `./pmb.sh chroot -r -- apk version -l '<'`
should list nothing. The host needs the `loop` module (`sudo modprobe loop`).

The images: `work/chroot_native/home/pmos/rootfs/samsung-dream2lte.img`
(rootfs) and `work/chroot_rootfs_samsung-dream2lte/boot/boot.img`.

## Install

From ARMtix over SSH:

```sh
P=root@172.16.42.1
cat samsung-dream2lte.img | ssh $P 'dd of=/dev/sda17 bs=4M conv=fsync'
cat boot.img | ssh $P 'dd of=/dev/sda7 bs=1M conv=fsync && reboot'
```

or from TWRP over adb (`dd` to `/dev/block/sda17` and `/dev/block/sda7`).
Then log in as the user from `cfg/` (SSH: `ssh <user>@172.16.42.1`).

## Back to ARMtix

Flash the ARMtix boot image (`~/work/mainline-dream2lte/out/boot-mainline.img`,
built by `tools/flash-ssh.sh` there) to sda7, from pmOS over SSH
(`sudo dd ...`) or from TWRP.
