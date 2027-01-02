set -euo pipefail
cp -a /usr/share/archiso/configs/releng /profile
cd /profile
sed -i 's/^iso_name=.*/iso_name="assay-linux"/;s/^iso_publisher=.*/iso_publisher="Assay Linux"/;s/^iso_application=.*/iso_application="Assay Linux Live"/' profiledef.sh
echo 'kernel_params_x86_64="console=ttyS0,115200n8 console=tty0"' >> profiledef.sh
sed -i 's/Arch Linux/Assay Linux/g;s/install medium/live medium/g' syslinux/*.cfg efiboot/loader/entries/*.conf
sed -i "s/^ParallelDownloads = .*/ParallelDownloads = 12/" pacman.conf
echo fastfetch >> packages.x86_64
cd airootfs
echo assay > etc/hostname
echo 'Assay Linux' > etc/motd
rm -f etc/systemd/system/multi-user.target.wants/sshd.service
mkdir -p usr/share/assay
cat > usr/share/assay/os-release <<'END'
NAME="Assay Linux"
PRETTY_NAME="Assay Linux"
ID=assay
ID_LIKE=arch
BUILD_ID=rolling
END
cp /scripts/branding.hook etc/pacman.d/hooks/
install -Dm644 /assets/branding/fastfetch-logo.txt usr/share/assay/fastfetch-logo.txt
install -Dm644 /assets/branding/fastfetch.jsonc root/.config/fastfetch/config.jsonc
cp -r etc/systemd/system/{getty@tty1,serial-getty@ttyS0}.service.d
echo '[[ -o interactive && -t 1 ]] && fastfetch' >> root/.zlogin
cd /
mkarchiso -v -w /work -o /result /profile
for iso in /result/*.iso; do
    tmp=$(mktemp /out/.iso.XXXXXXXX)
    install -m644 "$iso" "$tmp"
    mv -f "$tmp" "/out/${iso##*/}"
done
