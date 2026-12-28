#!/usr/bin/env bash
# 2: run inside Hyprland. plugins, then move /boot off the EFI partition
set -e
cd "$(dirname "$(readlink -f "$0")")/.."
[ "$EUID" -ne 0 ] || { echo "run as your user, not root"; exit 1; }

# puts the command on the prompt: edit it, then press enter
ask() { local c; echo; read -e -r -i "$1" -p '$ ' c; until eval "$c"; do read -e -r -i "$c" -p "failed, retry: " c; done; }

! mountpoint -q /efi || { echo '/efi is already mounted: the move was already done'; exit 1; }
[ ! -e /etc/pacman.d/hooks/00-snapshot.hook ] || { echo 'remove 00-snapshot.hook first'; exit 1; }

# hyprland plugins
sudo install -Dm755 root/usr/local/bin/hyprpm-after-update /usr/local/bin/hyprpm-after-update
sudo install -Dm644 root/etc/pacman.d/hooks/hyprpm.hook /etc/pacman.d/hooks/hyprpm.hook
hyprpm update
hyprpm add https://github.com/gfhdhytghd/hymission
hyprpm enable hymission
hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
hyprpm enable scrolloverview
hyprpm add https://github.com/virtcode/hypr-dynamic-cursors
hyprpm enable dynamic-cursors

sudo install -m755 root/usr/local/bin/{snap-take,btrfs-rollback} /usr/local/bin/

# move /boot
read -e -r -i "$(findmnt -no SOURCE /boot)" -p 'EFI partition: ' EFI
sudo cp -a /boot /root/boot-backup &&
sudo umount /boot &&
sudo mkdir -p /efi /boot/grub &&
sudo mount "$EFI" /efi &&
sudo cp /efi/vmlinuz-* /boot/ &&
sudo cp -r /efi/grub/. /boot/grub/ &&
sudo sed -i '/[[:space:]]\/boot[[:space:]]/ s|/boot|/efi|' /etc/fstab &&
sudo systemctl daemon-reload &&
echo "MOVE OK" || { echo 'MOVE FAILED: fix it before rebooting'; exit 1; }

sudo cp /etc/mkinitcpio.conf /etc/mkinitcpio.conf.bak
sudo sed -i 's/^HOOKS=.*/HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems resume fsck grub-btrfs-overlayfs)/' /etc/mkinitcpio.conf
sudo mkinitcpio -P
sudo grub-install --target=x86_64-efi --efi-directory=/efi --boot-directory=/boot --bootloader-id=GRUB
sudo grub-install --target=x86_64-efi --efi-directory=/efi --boot-directory=/boot --removable
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo grep -m2 vmlinuz /boot/grub/grub.cfg

echo 'Done. Reboot, then run 3-finish.sh'
ask 'sudo reboot'
