#!/usr/bin/env bash
# 3: snapshots, boot splash, services, extras
set -e
cd "$(dirname "$(readlink -f "$0")")/.."
[ "$EUID" -ne 0 ] || { echo "run as your user, not root"; exit 1; }

# puts the command on the prompt: edit it, then press enter
ask() { local c; echo; read -e -r -i "$1" -p '$ ' c; until eval "$c"; do read -e -r -i "$c" -p "failed, retry: " c; done; }

mountpoint -q /efi && ! mountpoint -q /boot || { echo 'new /boot layout not active: run 2 and reboot first'; exit 1; }

# snapshots
sudo sh -c 'rm -f /efi/vmlinuz-* /efi/initramfs-* && rm -rf /efi/grub'
[ -e /etc/snapper/configs/root ] || sudo snapper -c root create-config /
sudo sed -i 's/^TIMELINE_CREATE=.*/TIMELINE_CREATE="no"/' /etc/snapper/configs/root
sudo systemctl disable --now snapper-timeline.timer
sudo tee -a /etc/default/grub-btrfs/config >/dev/null <<'EOF'
GRUB_BTRFS_SUBMENUNAME="Snapshots"
GRUB_BTRFS_LIMIT="40"
GRUB_BTRFS_TITLE_FORMAT=("description" "snapshot")
EOF
sudo install -m644 root/etc/pacman.d/hooks/{00-snapshot,95-grub-install}.hook /etc/pacman.d/hooks/
sudo install -m644 root/etc/systemd/system/snap-{boot.service,timer.service,timer.timer} /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now snap-boot.service grub-btrfsd.service
sudo snap-take manual
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo systemctl enable --now snap-timer.timer
systemctl list-timers snap-timer.timer --no-pager
sudo snapper -c root list

# plymouth
sudo install -Dm644 root/usr/share/fonts/OTF/FOT-Matisse-Pro.otf /usr/share/fonts/OTF/FOT-Matisse-Pro.otf
sudo install -Dm644 root/etc/fonts/conf.d/00-matisse.conf /etc/fonts/conf.d/00-matisse.conf
sudo mkdir -p /usr/share/plymouth/themes /etc/plymouth /etc/mkinitcpio.conf.d
sudo cp -r root/usr/share/plymouth/themes/ds3 /usr/share/plymouth/themes/
sudo install -m644 root/etc/plymouth/plymouthd.conf /etc/plymouth/plymouthd.conf
sudo install -m644 root/etc/mkinitcpio.conf.d/99-ds3-plymouth.conf /etc/mkinitcpio.conf.d/
sudo sed -i '/^HOOKS=/{/plymouth/!s/udev/& plymouth/}' /etc/mkinitcpio.conf
sudo mkinitcpio -P

# systemd
sudo install -m644 root/etc/systemd/system/bluetooth-unblock.service /etc/systemd/system/
sudo install -Dm755 root/usr/lib/systemd/system-sleep/keyboard-power-wake.sh /usr/lib/systemd/system-sleep/keyboard-power-wake.sh
sudo install -Dm644 root/etc/sysctl.d/99-sysrq.conf /etc/sysctl.d/99-sysrq.conf
sudo systemctl daemon-reload
sudo systemctl enable bluetooth-unblock.service
systemctl --user enable --now skwd-walld.service
sudo install -Dm644 root/etc/keyd/default.conf /etc/keyd/default.conf
sudo systemctl enable --now keyd
sudo install -m644 root/etc/systemd/logind.conf /etc/systemd/logind.conf

# gestures (starts after the next login)
sudo gpasswd -a "$USER" input
libinput-gestures-setup autostart

# open folders in gtk
f=~/.config/xdg-desktop-portal/hyprland-portals.conf
grep -q FileChooser "$f" || sed -i '$a org.freedesktop.impl.portal.FileChooser=gtk' "$f"
systemctl --user restart xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
xdg-mime default org.gnome.Nautilus.desktop inode/directory

# openmouse, brokkr
sudo install -Dm644 root/etc/udev/rules.d/70-attackshark.rules /etc/udev/rules.d/70-attackshark.rules
sudo install -Dm644 root/etc/udev/rules.d/51-brokkr-samsung.rules /etc/udev/rules.d/51-brokkr-samsung.rules
sudo udevadm control --reload-rules
sudo udevadm trigger

# waydroid wifi
sudo systemctl start waydroid-container
sudo systemctl enable iptables
sudo iptables -I FORWARD -i waydroid0 -j ACCEPT
sudo iptables -I FORWARD -o waydroid0 -j ACCEPT
sudo iptables -t nat -I POSTROUTING -s 192.168.240.0/24 -j MASQUERADE
sudo iptables-save | sudo tee /etc/iptables/iptables.rules

# git
ask 'ssh-keygen -t ed25519 -C ""'
ask 'git config --global user.name "aerethium"'
ask 'git config --global user.email "302626587+aerethium@users.noreply.github.com"'

# grubsouls
sudo mkdir -p /boot/grub/themes
sudo cp -r root/boot/grub/themes/grubsouls /boot/grub/themes/
sudo python3 - /boot/grub/themes/grubsouls /boot/grub/grub.cfg /boot/grub/grub-btrfs.cfg <<'EOF'
import os, re, struct, sys, zlib
theme = sys.argv[1]
classes = set()
for c in sys.argv[2:]:
    if os.path.exists(c):
        classes |= set(re.findall(r"--class\s+'?([A-Za-z0-9_.+-]+)", open(c, errors='ignore').read()))
def chunk(t, d):
    return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
W = H = 52
png = (b'\x89PNG\r\n\x1a\n'
       + chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 6, 0, 0, 0))
       + chunk(b'IDAT', zlib.compress(b''.join(b'\x00' + b'\x00' * (W * 4) for _ in range(H))))
       + chunk(b'IEND', b''))
icons = os.path.join(theme, 'icons')
os.makedirs(icons, exist_ok=True)
made = []
for cl in sorted(classes):
    p = os.path.join(icons, cl + '.png')
    if not os.path.exists(p):
        open(p, 'wb').write(png)
        made.append(cl)
print("classes seen:", ' '.join(sorted(classes)))
print("created blank icons for:", ' '.join(made) or "(none needed)")
EOF
grep -q '^#\?GRUB_THEME=' /etc/default/grub \
  && sudo sed -i 's|^#\?GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/grubsouls/theme.txt"|' /etc/default/grub \
  || echo 'GRUB_THEME="/boot/grub/themes/grubsouls/theme.txt"' | sudo tee -a /etc/default/grub
sudo grub-mkconfig -o /boot/grub/grub.cfg

# final check: copies only missing files, then lists what differs
rsync -a --ignore-existing root/Home/ ~/
sudo rsync -rltEO --ignore-existing root/etc root/usr root/boot /
rsync -rlcn --out-format='%n' root/Home/ ~/
sudo rsync -rlcn --out-format='%n' root/etc root/usr root/boot /

echo
echo 'Manual: run syncthing, copy the Obsidian vault, set its folder to send/receive and test it.'
ask 'sudo reboot'
