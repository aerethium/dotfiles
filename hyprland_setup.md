---
> [!IMPORTANT]
> Replace the placeholders, such as `wifi ssid`, `password` and `/dev/nvme0n1(efi/esp partition)`, with your own values before running a command.

**What is required:**
- **a working minimal arch installation with these packages: **

```sh
sudo pacman -S neovim networkmanager git base-devel rust cargo python
```

- see the installation steps in [arch_install.md](arch_install.md)
- **shall be copied in place from the dotfiles repo (with correct order):**

# read first

> [!IMPORTANT]
> run every copy command from the **repo root** (the folder that holds `root/`), not from inside `root/`
- i use the username `aerethium`, some files and links point to `/home/aerethium`
- the order matters, follow the sections from top to bottom

```sh
git clone https://github.com/aerethium/dotfiles.git ~/home/github.aerethium/repos/dotfiles
cd ~/home/github.aerethium/repos/dotfiles
```

# connecting to wifi

```sh
nmcli device wifi connect "wifi ssid" password "password"
```

# enabling multilib

- enable the multilib repo (uncomment its two lines)

```sh
sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
```

```sh
sudo pacman -Syu
```

# compiling paru from source

```sh
cd ~
git clone https://aur.archlinux.org/paru.git
```

```sh
cd paru
```

```sh
makepkg -si
```

```sh
cd ~/home/github.aerethium/repos/dotfiles
```

# installing essential packages

```sh
pac=(
  # Audio
  pipewire pipewire-pulse pipewire-jack pipewire-alsa wireplumber pavucontrol wiremix cava libpulse speech-dispatcher
  # 32-bit libs
  lib32-mesa lib32-vulkan-icd-loader lib32-libglvnd lib32-alsa-plugins lib32-libpulse
  # Hyprland and session
  hyprland hyprpm uwsm sddm hyprlock hypridle hyprsunset hyprpolkitagent hyprpicker xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xdg-user-dirs xdg-utils polkit fprintd seahorse 
  # Desktop shell and utilities
  swaync awww quickshell gtk4-layer-shell grim wf-recorder wl-clipboard cliphist wtype brightnessctl ddcutil libnotify zenity slurp playerctl 
  # Qt
  qt5-wayland qt6-wayland qt5ct qt6ct kvantum qt6-base qt6-declarative qt6-shadertools qt6-svg qt6-imageformats qt6-multimedia qt6-multimedia-ffmpeg qt6-quick3d qt6-5compat
  # Theming
  nwg-look gnome-themes-extra adw-gtk-theme papirus-icon-theme dconf
  # Fonts
  noto-fonts noto-fonts-emoji ttf-nerd-fonts-symbols otf-font-awesome woff2-font-awesome ttf-jetbrains-mono-nerd ttf-material-symbols-variable inter-font
  # Bluetooth and network
  bluez bluez-utils bluetui iw network-manager-applet curl socat sshfs
  # Power
  power-profiles-daemon upower
  # Files and storage
  nautilus dolphin gvfs-mtp ffmpegthumbnailer sushi btrfs-progs fuse3 ntfs-3g exfatprogs gparted testdisk baobab unzip tree rsync rclone syncthing veracrypt
  # Boot, snapshots and install
  grub efibootmgr grub-btrfs snapper plymouth arch-install-scripts keyd inotify-tools
  # Shell
  kitty zsh zsh-autosuggestions zsh-completions zsh-doc zsh-history-substring-search zsh-lovers zsh-syntax-highlighting zshdb zellij
  # CLI tools
  fzf yazi zoxide lsd bat jq btop nvtop fastfetch cmatrix man-db man-pages
  # Development
  clang gcc gdb cmake meson cpio jdk25-openjdk nodejs npm python python-pip python-pipx python-gobject python-cryptography python-evdev libadwaita git-filter-repo lazygit docker docker-compose ollama
  # Virtualization
  libvirt qemu-full qemu-img virt-manager virt-viewer virt-install libosinfo guestfs-tools dnsmasq iptables swtpm edk2-ovmf waydroid
  # Android and remote
  android-tools android-udev scrcpy kdeconnect wayvnc freerdp
  # Media and graphics
  mpv ffmpeg imv obs-studio gimp imagemagick tesseract tesseract-data-eng qrencode zbar
  # Gaming
  steam lutris wine winetricks mangohud goverlay
  # Apps
  discord qbittorrent torbrowser-launcher flatpak gnome-software gnome-tweaks gnome-control-center extension-manager metadata-cleaner mission-center cpu-x kdiskmark
  # GStreamer codecs
  gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav
)
sudo pacman -S --needed "${pac[@]}"
```

```sh
aur=(
  # Fonts
    otf-space-grotesk
  # Desktop and wallpapers
    mpvpaper linux-wallpaperengine-git skwd-wall-v2-bin skwd-lens-bin snappy-switcher libinput-gestures
  # Apps
  zen-browser-bin obsidian-bin whatsapp-linux-desktop-bin telegram-desktop-bin vencord-installer localsend-bin freedownloadmanager pacseek-bin
  # Media
  tauon-music-box stremio hypnotix gpu-screen-recorder
  # Gaming
  geforcenow-electron-bin an-anime-game-launcher-bin sklauncher-bin xclicker
  # System and hardware
  ventoy-bin brokkr-flash-appimage angrysearch qdiskinfo ryzenadj apfs-fuse-git libfprint-goodix55b4 
  # Terminal fun
  neofetch peaclock lavat-git fetch-git pipes.sh asciiquarium sl nyancat figlet cowsay fortune-mod
)
paru -S --needed "${aur[@]}"
```

# installing additional apps and packages

```sh
pipx ensurepath
```

```sh
pipx install norminette
```

```sh
pipx install tldr
```

```sh
pipx ensurepath
```

```sh
source ~/.zshrc
```

```sh
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

```sh
flatpak update
```

`reboot`

```sh
flat=(
  # Stores and Flatpak tools
  io.github.kolunmi.Bazaar com.github.tchx84.Flatseal
  # Gaming and Windows apps
  org.vinegarhq.Sober com.usebottles.bottles app.twintaillauncher.ttl
  # Communication
  dev.vencord.Vesktop
  # AI and text tools
  com.jeffser.Alpaca com.github.tenderowl.frog
  # Audio and music
  io.bassi.Amberol org.gnome.Music io.github.seadve.Mousai com.rafaelmardojai.Blanket
  # Video
  org.gnome.Showtime de.schmidhuberj.tubefeeder org.nickvision.tubeconverter org.kde.kdenlive
  # Photos and camera
  org.gnome.Loupe org.gnome.Snapshot
  # Everyday utilities
  org.gnome.Maps org.gnome.clocks org.gnome.Calendar org.gnome.Calculator
  # Files and sync
  io.github.zarestia_dev.rclone-manager
)
flatpak install flathub -y "${flat[@]}"
```

# caelestia connect

```sh
cd ~
git clone https://github.com/KingSahil/caelestia-connect
```

```sh
cd caelestia-connect
./install.sh
```

```sh
cd ~/home/github.aerethium/repos/dotfiles
```

# installing hyprland plugins

- copy the plugin rebuild hook and its script first

```sh
sudo install -Dm755 root/usr/local/bin/hyprpm-after-update /usr/local/bin/hyprpm-after-update
sudo install -Dm644 root/etc/pacman.d/hooks/hyprpm.hook /etc/pacman.d/hooks/hyprpm.hook
```

```sh
hyprpm update
```

# hymission

```sh
hyprpm add https://github.com/gfhdhytghd/hymission
```

```sh
hyprpm enable hymission
```

# scroll overview

```sh
hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
```

```sh
hyprpm enable scrolloverview
```

# hypr dynamic cursor

```sh
hyprpm add https://github.com/virtcode/hypr-dynamic-cursors
```

```sh
hyprpm enable dynamic-cursors
```

# installing mac San Francisco Pro font

```sh
(set -e; sudo pacman -S --needed 7zip libarchive curl; cd "$(mktemp -d)"; curl -fLO https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg; 7z x -y SF-Pro.dmg >/dev/null; 7z x -y "$(find . -name '*.pkg' | head -1)" -opkg >/dev/null; bsdtar -xf "$(find pkg -name 'Payload*' | head -1)"; mkdir -p ~/.local/share/fonts; find . -name '*.?tf' -exec cp {} ~/.local/share/fonts/ \; ; fc-cache -f; fc-list : family | grep 'SF Pro' | sort -u)
```

```sh
gsettings set org.gnome.desktop.interface font-name 'SF Pro Text 11'
```
# copying the desktop configs

```sh
mkdir -p ~/home ~/Projects ~/Pictures/Screenshots ~/.config ~/.local/bin ~/.local/lib ~/.local/share
```

- hyprland, terminal, editor and tools

```sh
cp -a root/Home/.config/{hypr,kitty,lazygit,nvim,btop,nvtop,lsd,fontconfig,swaync,snappy-switcher,skwd-wall-v2} ~/.config/
cp -a root/Home/.config/libinput-gestures.conf ~/.config/
```

- ryoku bar, its modules and the screenshot tool

```sh
cp -a root/Home/bar-fork ~/
cp -a root/Home/.local/lib/. ~/.local/lib/
cp -a root/Home/.config/{ryoku,quickshell} ~/.config/
cp -a root/Home/.local/share/ryoku ~/.local/share/
ln -sfn ~/bar-fork/ryoku/shell/quickshell/ryoshot ~/.config/quickshell/ryoshot
```

- own scripts and audio preset

```sh
cp -a root/Home/.local/bin/. ~/.local/bin/
cp -a root/Home/.local/share/easyeffects ~/.local/share/
```

# starting essential services

- copy the login theme before enabling sddm

```sh
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo cp -r root/usr/share/sddm/themes/orbital /usr/share/sddm/themes/
sudo install -Dm644 root/etc/sddm.conf.d/10-theme.conf /etc/sddm.conf.d/10-theme.conf
```

```sh
sudo systemctl enable sddm
```

```sh
sudo systemctl enable bluetooth
```

```sh
sudo systemctl enable power-profiles-daemon
```

```sh
systemctl --user enable --now pipewire pipewire-pulse wireplumber
```

```sh
systemctl --user enable syncthing
```

```sh
systemctl --user start syncthing
```

```sh
fc-cache -fv
```

```sh
sudo loginctl enable-linger $USER
```

`reboot`

# setuping a working obsidian vault

- `reboot`
- type **syncthing** in the terminal
- copy the obsidian vault folder to the laptop storage
- set up the obsidian folder syncthing settings
- test its working in send/receive

# applying dark theme and mac os theme

> [!IMPORTANT]
> run them in the right order

### mac os tahoe dark theme and icons

```sh
cd ~/home/github.aerethium/repos/dotfiles
mkdir -p ~/.themes ~/.local/share/icons
cp -a root/Home/.themes/Tahoe-Dark-Orange ~/.themes/
cp -a root/Home/.gtkrc-2.0 ~/
cp -a root/Home/.config/{gtk-3.0,gtk-4.0,qt5ct,qt6ct,nwg-look} ~/.config/
cp -a root/Home/.local/share/icons/MacOS-Like-Dark ~/.local/share/icons/
```

### dark theme

```sh
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
```

```sh
gsettings set org.gnome.desktop.interface gtk-theme 'Tahoe-Dark-Orange'
```

```sh
gsettings set org.gnome.desktop.interface icon-theme 'MacOS-Like-Dark'
```

```sh
mkdir -p ~/.config/xdg-desktop-portal
```

- write the portal settings file

```sh
printf '%s\n' '[preferred]' 'default=hyprland;gtk' 'org.freedesktop.impl.portal.Settings=gtk' > ~/.config/xdg-desktop-portal/hyprland-portals.conf
```

# twilight cursor

```sh
sudo cp -r root/usr/share/icons/Twilight-cursors /usr/share/icons/
cp -a root/Home/.local/share/icons/Twilight-svg ~/.local/share/icons/
sudo install -Dm644 root/etc/environment /etc/environment
```

- the magnify settings are already in `lookandfeel.lua`, which comes with the **hypr** folder

```sh
gsettings set org.gnome.desktop.interface cursor-theme 'Twilight-cursors'
```

`reboot`
# oh my zsh

```sh
sudo usermod -s /usr/bin/zsh $USER
```

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

- finish the powerlevel10k section below, then copy the shell files (this replaces the `.zshrc` oh my zsh just made)

```sh
zsh
```

```sh
source ~/.zshrc
```

`reboot`

# powerlevel10k

```sh
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
```

```sh
cd ~/home/github.aerethium/repos/dotfiles
cp -a root/Home/{.zshrc,.p10k.zsh,.bashrc} ~/
```

- open a new terminal to load them

# fingerprint unlock

```sh
cd ~/home/github.aerethium/repos/dotfiles
sudo install -m644 root/etc/pam.d/{sddm,sudo,hyprlock} /etc/pam.d/
```

```sh
fprintd-enroll -f right-index-finger
```

```sh
fprintd-enroll -f left-index-finger
```

```sh
fprintd-enroll -f right-thumb
```

# cachy os repo

```sh
cd ~
```

```sh
/lib/ld-linux-x86-64.so.2 --help | grep supported
```

```sh
curl https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
```

```sh
tar xvf cachyos-repo.tar.xz
```

```sh
cd cachyos-repo
```

```sh
sudo ./cachyos-repo.sh
```

```sh
cd ~
```

```sh
rm -rf cachyos-repo cachyos-repo.tar.xz
```

```sh
cd ~/home/github.aerethium/repos/dotfiles
```

```sh
sudo pacman -Syu
```

```sh
grep -n "^\[" /etc/pacman.conf
```

# cachy os kernel and scheduler

### kernel

```sh
sudo pacman -S linux-cachyos linux-cachyos-headers
```

### scheduler

```sh
sudo pacman -S scx-scheds scx-tools
```

```sh
sudo mkdir -p /etc/scx_loader
```

```sh
sudo cp /usr/share/scx_loader/config.toml /etc/scx_loader/config.toml
```

- set the default scheduler and mode at the top of the file

```sh
sudo sed -i '/^default_\(sched\|mode\) *=/d' /etc/scx_loader/config.toml
sudo sed -i '1i default_sched = "scx_bpfland"\ndefault_mode = "Gaming"' /etc/scx_loader/config.toml
```

```sh
sudo systemctl enable --now scx_loader.service
```

### grub default cachy os kernel

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

- locate the cachy os kernel boot menu entry first:

```sh
grep menuentry /boot/grub/grub.cfg
```

- remove `GRUB_SAVEDEFAULT` and set the cachy os entry as default (change the name if yours differs)

```sh
sudo sed -i -e '/^GRUB_SAVEDEFAULT=/d' -e 's|^GRUB_DEFAULT=.*|GRUB_DEFAULT="Advanced options for Arch Linux>Arch Linux, with Linux linux-cachyos"|' /etc/default/grub
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

# macshell

```sh
cp -a root/Home/.config/{hypr-macshell,macbar,macdock,maclock,macshell,macwidgets} ~/.config/
cp -a root/Home/.local/share/{macshell,sounds} ~/.local/share/
```

- now make the symlinks from the files in ~/.local/share/macshell/bin/

```sh
mkdir -p ~/.local/bin
ln -sf ~/.local/share/macshell/bin/macshell-start ~/.local/bin/
chmod +x ~/.local/share/macshell/bin/* ~/.local/bin/*
```

# hibernation

```sh
sudo install -m644 root/etc/default/grub /etc/default/grub
```

```sh
sudo sed -i 's/ resume=UUID=[^ "]*//' /etc/default/grub
```

```sh
SWAP_UUID=$(lsblk -rno UUID,FSTYPE | awk '$2=="swap"{print $1}')
```

```sh
echo "$SWAP_UUID"
```

```sh
grep -q 'resume=' /etc/default/grub || sudo sed -i "s|^\(GRUB_CMDLINE_LINUX_DEFAULT=\"[^\"]*\)\"|\1 resume=UUID=$SWAP_UUID\"|" /etc/default/grub
```

```sh
echo 'w /sys/power/image_size - - - - 0' | sudo tee /etc/tmpfiles.d/hibernation_image_size.conf
```

```sh
grep -qE '^HOOKS=.*(resume|systemd)' /etc/mkinitcpio.conf || sudo sed -i '/^HOOKS=/s/filesystems/& resume/' /etc/mkinitcpio.conf
```

```sh
sudo mkinitcpio -P
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

`reboot`

# snapshots

- make sure `0-snapshot.hook` is not in `/etc/pacman.d/hooks/00-snapshot.hook` yet

```sh
cd ~/home/github.aerethium/repos/dotfiles
sudo install -m755 root/usr/local/bin/{snap-take,btrfs-rollback} /usr/local/bin/
```

```sh
sudo chmod +x /usr/local/bin/snap-take /usr/local/bin/btrfs-rollback
```

```sh
sudo cp -a /boot /root/boot-backup &&
sudo umount /boot &&
sudo mkdir -p /efi /boot/grub &&
sudo mount /dev/nvme0n1(efi/esp partition) /efi &&
sudo cp /efi/vmlinuz-* /boot/ &&
sudo cp -r /efi/grub/. /boot/grub/ &&
sudo sed -i '/[[:space:]]\/boot[[:space:]]/ s|/boot|/efi|' /etc/fstab &&
sudo systemctl daemon-reload &&
echo "MOVE OK"
```

```sh
sudo cp /etc/mkinitcpio.conf /etc/mkinitcpio.conf.bak
```

```sh
sudo sed -i 's/^HOOKS=.*/HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block filesystems resume fsck grub-btrfs-overlayfs)/' /etc/mkinitcpio.conf
```

```sh
sudo mkinitcpio -P
```

```sh
sudo grub-install --target=x86_64-efi --efi-directory=/efi --boot-directory=/boot --bootloader-id=GRUB
```

```sh
sudo grub-install --target=x86_64-efi --efi-directory=/efi --boot-directory=/boot --removable
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

```sh
sudo grep -m2 vmlinuz /boot/grub/grub.cfg
```

`reboot`

```sh
sudo rm /efi/vmlinuz-* /efi/initramfs-* && sudo rm -r /efi/grub
```

```sh
sudo snapper -c root create-config /
```

```sh
sudo sed -i 's/^TIMELINE_CREATE=.*/TIMELINE_CREATE="no"/' /etc/snapper/configs/root
```

```sh
sudo systemctl disable --now snapper-timeline.timer
```

```sh
sudo tee -a /etc/default/grub-btrfs/config >/dev/null <<'EOF'
GRUB_BTRFS_SUBMENUNAME="Snapshots"
GRUB_BTRFS_LIMIT="40"
GRUB_BTRFS_TITLE_FORMAT=("description" "snapshot")
EOF
```

- only now, copy the snapshot and grub hooks:

```sh
cd ~/home/github.aerethium/repos/dotfiles
sudo install -m644 root/etc/pacman.d/hooks/{00-snapshot,95-grub-install}.hook /etc/pacman.d/hooks/
sudo install -m644 root/etc/systemd/system/snap-{boot.service,timer.service,timer.timer} /etc/systemd/system/
```

then:

```sh
sudo systemctl daemon-reload
```

```sh
sudo systemctl enable --now snap-boot.service grub-btrfsd.service
```

```sh
sudo snap-take manual
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now snap-timer.timer
systemctl list-timers snap-timer.timer
```

```sh
sudo snapper -c root list
```

## usage:

```sh
sudo snap-take manual          # take a snapshot
```

```sh
sudo snapper -c root list      # list snapshots
```

- when something breaks, run **sudo btrfs-rollback N**, where **N** is the snapshot's number, then reboot. that's the only step that makes a snapshot permanent

# plymouth boot splash

> [!IMPORTANT]
> after the snapshots section, because it rewrites the `HOOKS` line

```sh
sudo install -Dm644 root/usr/share/fonts/OTF/FOT-Matisse-Pro.otf /usr/share/fonts/OTF/FOT-Matisse-Pro.otf
sudo install -Dm644 root/etc/fonts/conf.d/00-matisse.conf /etc/fonts/conf.d/00-matisse.conf
sudo mkdir -p /usr/share/plymouth/themes /etc/plymouth /etc/mkinitcpio.conf.d
sudo cp -r root/usr/share/plymouth/themes/ds3 /usr/share/plymouth/themes/
sudo install -m644 root/etc/plymouth/plymouthd.conf /etc/plymouth/plymouthd.conf
sudo install -m644 root/etc/mkinitcpio.conf.d/99-ds3-plymouth.conf /etc/mkinitcpio.conf.d/
```

```sh
sudo sed -i '/^HOOKS=/{/plymouth/!s/udev/& plymouth/}' /etc/mkinitcpio.conf
```

```sh
sudo mkinitcpio -P
```

# systemd

```sh
sudo install -m644 root/etc/systemd/system/bluetooth-unblock.service /etc/systemd/system/
sudo install -Dm755 root/usr/lib/systemd/system-sleep/keyboard-power-wake.sh /usr/lib/systemd/system-sleep/keyboard-power-wake.sh
sudo install -Dm644 root/etc/sysctl.d/99-sysrq.conf /etc/sysctl.d/99-sysrq.conf
```

```sh
sudo systemctl daemon-reload
```

```sh
sudo systemctl enable bluetooth-unblock.service
```

```sh
systemctl --user enable --now skwd-walld.service 
```

```sh
sudo install -Dm644 root/etc/keyd/default.conf /etc/keyd/default.conf
```

```sh
sudo systemctl enable --now keyd
```

```sh
sudo install -m644 root/etc/systemd/logind.conf /etc/systemd/logind.conf
```

`reboot`

# additional configs

### libinput 4 fingers down to mute

```sh
sudo gpasswd -a $USER input
```

```sh
libinput-gestures-setup autostart
```

```sh
libinput-gestures-setup start
```

`reboot`

### open folders in gtk

```sh
mkdir -p ~/.config/xdg-desktop-portal
```

- add the gtk file chooser line, only if it is missing

```sh
f=~/.config/xdg-desktop-portal/hyprland-portals.conf
grep -q FileChooser "$f" || sed -i '$a org.freedesktop.impl.portal.FileChooser=gtk' "$f"
```

```sh
systemctl --user restart xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
```

```sh
xdg-mime default org.gnome.Nautilus.desktop inode/directory
```

### openmouse permission

```sh
cd ~/home/github.aerethium/repos/dotfiles
sudo install -Dm644 root/etc/udev/rules.d/70-attackshark.rules /etc/udev/rules.d/70-attackshark.rules
   sudo udevadm control --reload-rules
   sudo udevadm trigger
```

### waydroid wifi

```sh
sudo systemctl start waydroid-container
```

```sh
sudo systemctl enable iptables
```

```sh
sudo iptables -I FORWARD -i waydroid0 -j ACCEPT
```

```sh
sudo iptables -I FORWARD -o waydroid0 -j ACCEPT
```

```sh
sudo iptables -t nat -I POSTROUTING -s 192.168.240.0/24 -j MASQUERADE
```

```sh
sudo iptables-save | sudo tee /etc/iptables/iptables.rules
```

### brokkr

```sh
sudo install -Dm644 root/etc/udev/rules.d/51-brokkr-samsung.rules /etc/udev/rules.d/51-brokkr-samsung.rules
```

```sh
sudo udevadm control --reload-rules
```

```sh
sudo udevadm trigger
```

# git

```sh
ssh-keygen -t ed25519 -C ""
```

```sh
git config --global user.name "aerethium"
```

```sh
git config --global user.email "302626587+aerethium@users.noreply.github.com"
```

# grubsouls

```sh
sudo mkdir -p /boot/grub/themes
sudo cp -r root/boot/grub/themes/grubsouls /boot/grub/themes/
```

```sh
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
```

```sh
grep -q '^#\?GRUB_THEME=' /etc/default/grub \
  && sudo sed -i 's|^#\?GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/grubsouls/theme.txt"|' /etc/default/grub \
  || echo 'GRUB_THEME="/boot/grub/themes/grubsouls/theme.txt"' | sudo tee -a /etc/default/grub
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```


# final check: copy anything missed

- copies only files that don't exist yet, it never overwrites

```sh
cd ~/home/github.aerethium/repos/dotfiles
rsync -a --ignore-existing root/Home/ ~/
sudo rsync -rltEO --ignore-existing root/etc root/usr root/boot /
```

- list what still differs from the repo (changes nothing):

```sh
rsync -rlcn --out-format='%n' root/Home/ ~/
sudo rsync -rlcn --out-format='%n' root/etc root/usr root/boot /
```

- `etc/default/grub` should differ (your new resume UUID). check anything else in the list

`reboot`
