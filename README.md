## Assay Linux live image

On Fedora with Podman, Make, Python 3, qemu-system-x86-core and edk2-ovmf,
run `make build` from this directory. This runs trusted build scripts in a
privileged rootful Arch container and caches downloads in the assay-cache
Podman volume. The first build needs internet access. To refresh the Arch
toolchain, pull docker.io/library/archlinux:latest and rebuild the builder
with `sudo podman build --no-cache -t assay-builder .`.

- `make run` boots the newest dated ISO with VNC on 127.0.0.1 port 5900.
  Forward it with `ssh -N -L 5900:127.0.0.1:5900 user@server` and connect
  your viewer to localhost port 5900. Anyone on the server with access
  to that port can control the VM. Stop QEMU with Ctrl+C.
- `make run-serial` boots in the terminal. Press Ctrl+A then X to exit.
- `make test` boots BIOS and UEFI with no network or host disks and writes
  serial logs and PPM screenshots to out/. Inspect both screenshots for
  the logo. Set ISO to select a specific image.

The live system automatically logs in as root on tty1 and ttyS0 at 115200
baud. Use only with trusted physical and serial console access.
