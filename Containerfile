FROM docker.io/library/archlinux:latest
RUN echo 'Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch' > /etc/pacman.d/mirrorlist && pacman -Syu --needed --noconfirm archiso
