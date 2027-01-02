set -euo pipefail
images=(out/assay-linux-*-x86_64.iso)
iso=${ISO:-${images[-1]}}
[[ -f "$iso" ]] || { echo 'Build an ISO first' >&2; exit 1; }
args=(-machine q35,accel=kvm:tcg -m 3072 -smp 2 -nic none -cdrom "$iso" -boot d -no-reboot -display none)
case "$1" in
    vnc) args+=(-vnc 127.0.0.1:0) ;;
    serial|bios) args+=(-serial mon:stdio) ;;
    uefi)
        args+=(-serial mon:stdio
            -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE.fd
            -drive if=pflash,format=raw,snapshot=on,file=/usr/share/OVMF/OVMF_VARS.fd)
        ;;
    *) exit 2 ;;
esac
exec qemu-system-x86_64 "${args[@]}"
