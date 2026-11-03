# postmarketOS for the Galaxy S8+ (dream2lte), mainline kernel

postmarketOS (Phosh, systemd edge) on the kernel from
`~/work/mainline-dream2lte`. pmOS lives on the SYSTEM partition (sda17);
ARMtix stays on USERDATA (sda27). Both boot from BOOT (sda7): flash the boot
image of the system you want.

## Layout

- `pmb.sh`: pmbootstrap in the `pmb-env` Docker image (see `Dockerfile`),
  work dir `work/`, config `cfg/`
- `src/pmaports` (branch `dream2lte`): the packages, in `device/testing/`
  - `device-samsung-dream2lte`: deviceinfo, ALSA UCM profile (Speaker /
    Headphones), Bluetooth address from EFS
  - `linux-samsung-dream2lte`: the kernel; `/boot/vmlinuz` is the
    dream2lte boot shim carrying the Image and DTB (S-Boot can't boot a
    mainline Image itself), `/boot/dt.img` the Samsung DTBH image S-Boot
    wants. Config: `make-config.sh` (defconfig + the mainline repo's
    `config/dream2lte.fragment` + `pmos.fragment`)
  - `firmware-samsung-dream2lte`: Samsung blobs taken from the phone. **Not
    redistributable**, for local images only
- `src/pmbootstrap`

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
./pmb.sh build --force --src=/home/tot/work/pmos-dream2lte/linux-src linux-samsung-dream2lte
./pmb.sh build device-samsung-dream2lte firmware-samsung-dream2lte
./pmb.sh install --password <pw>
./pmb.sh export        # -> /tmp/postmarketOS-export/{boot.img,samsung-dream2lte.img}
```

## Install (from ARMtix over SSH)

```sh
P=root@172.16.42.1
cat samsung-dream2lte.img | ssh $P 'dd of=/dev/sda17 bs=4M conv=fsync'
cat boot.img | ssh $P 'dd of=/dev/sda7 bs=1M conv=fsync && reboot'
```

## Back to ARMtix

Flash the ARMtix boot image (`~/work/mainline-dream2lte/out/boot-mainline.img`,
built by `tools/flash-ssh.sh`) to sda7, from pmOS over SSH
(`ssh tot@172.16.42.1`, `sudo dd ...`) or from TWRP.
