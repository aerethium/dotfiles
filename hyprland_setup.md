---

- [?] whats required:
- ==🟣a working minimal arch installation with these packages: ==

```sh
sudo pacman -S nvim networkmanager git base-devel rust cargo python
```

- see the installation steps in: [[manual installation]]
- ==🟣shall be copied in place from the dotfiles repo (with correct order):==

# ==🟠files purposes==

### ==🟣/boot==

|File/folder's path|Purpose|
|---|---|
|grub/themes/grubsouls/|The GRUB menu theme, turned on by `GRUB_THEME` in `/etc/default/grub`.|

### ==🟣/usr/lib==

|File/folder's path|Purpose|
|---|---|
|systemd/system-sleep/keyboard-power-wake.sh|Runs before sleep so the built-in keyboard and power button can wake the laptop, while most other devices can't.|

### ==🟣/usr/local/bin==

|File/folder's path|Purpose|
|---|---|
|btrfs-rollback|Makes a chosen snapshot the main system, keeps the old one as a backup and reinstalls GRUB. Run it as `btrfs-rollback <number>`; it expects the EFI partition on `/efi`.|
|hyprpm-after-update|Rebuilds Hyprland plugins and sends a notification with the result. `hyprpm.hook` runs it.|
|snap-take|Takes a Snapper snapshot and keeps the last 10 of each type. The snapshot hook and services use it.|

### ==🟣/usr/share==

|File/folder's path|Purpose|
|---|---|
|fonts/OTF/FOT-Matisse-Pro.otf|The font used on the `ds3` boot splash.|
|icons/Twilight-cursors/|The mouse cursor for GTK and XWayland apps, set in the GTK configs and `environmentvariables.lua`.|
|plymouth/|Holds the `ds3` boot splash, selected by `plymouthd.conf`.|
|sddm/themes/orbital|The login screen theme, selected by `10-theme.conf`.|

### ==🟣/Home==

|File/folder's path|Purpose|
|---|---|
|bar-fork/assets/arch.svg|The logo on the bar, set in `.config/ryoku/brand.json`.|
|bar-fork/ryoku/shell/ipc/ryoku-shell|The program that runs the bar, started by `autostart.lua`.|
|bar-fork/ryoku/shell/scripts/|Helper programs for the bar. `ryoshot-warm` keeps the screenshot tool loaded so it opens faster.|
|bar-fork/ryoku/shell/quickshell/|The interface code for the bar and the screenshot tool.|
|.themes/Tahoe-Dark-Orange/|The GTK and GNOME Shell theme, applied by `autostart.lua`.|
|.local/bin/noti-log|Saves every notification to `~/Notifications`. SwayNC runs it.|
|.local/bin/skwd-login-repaint|Brings the wallpaper back after logging out and in again. Started by `autostart.lua`.|
|.local/bin/skwd-sync-awww|Copies skwd's wallpaper to `awww`, so MacShell and the lock screen show the same one. skwd runs it on each change.|
|.local/lib/qt6/qml/Ryoku/|Ryoku's QML modules, used by the bar and the screenshot tool.|
|.local/share/easyeffects/output/live_eq.json|The audio equalizer preset for EasyEffects.|
|.local/share/icons/MacOS-Like-Dark/|The icon theme, applied by `autostart.lua`.|
|.local/share/icons/Twilight-svg/|The cursor theme for Hyprland, selected in `/etc/environment`.|
|.local/share/macshell/|The scripts that install, start and update MacShell.|
|.local/share/sounds/macshell|MacShell's sounds, also used by the lock screen.|
|.config/hypr/|The Hyprland setup: startup apps, keys, rules, monitor, idle and night light.|
|.config/hypr-macshell/|MacShell's helper scripts for wallpapers and game mode.|
|.config/libinput-gestures.conf|Four-finger swipes: down mutes, left opens notifications, right closes them.|
|.config/macbar/settings.json|MacShell's main settings, also read by the lock screen. MacShell's own top bar is turned off here.|
|.config/macdock/settings.json|The dock settings.|
|.config/macdock/pinned.json|The apps pinned to the dock.|
|.config/maclock/settings.json|Lock screen setting for where the media player sits.|
|.config/macshell/env|Environment variables loaded before MacShell starts, such as the icon theme.|
|.config/macwidgets/settings.json|Desktop widget settings.|
|.config/quickshell/MacShell/|MacShell's interface code.|
|.config/quickshell/MacLock/|The lock screen, opened by its `lock-via-ipc.sh`.|
|.config/quickshell/ryoshot|A link to the screenshot tool in `bar-fork`. It points to `/home/aerethium`, so change it for another username.|
|.config/ryoku/|Settings for the bar, its theme and the screenshot tool.|

### ==🟣/etc==

| File/folder's path                       | Purpose                                                                                                                          |
| ---------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| default/grub                             | GRUB settings: theme, splash, resume from hibernation and the default kernel. Replace the `resume=UUID` with your own swap UUID. |
| environment                              | Sets the Hyprland cursor to `Twilight-svg` and the cursor sizes.                                                                 |
| fonts/conf.d/00-matisse.conf             | Turns off smoothing for the Matisse font so it looks sharp on the boot splash.                                                   |
| keyd/default.conf                        | Pressing left Super and L at the same instant locks the screen, by sending `SUPER+SHIFT+L`. Needs the `keyd` service.            |
| mkinitcpio.conf.d/99-ds3-plymouth.conf   | Adds the Matisse font, its config and the text libraries to the boot image for the splash.                                       |
| pacman.d/hooks/hyprpm.hook               | Runs `hyprpm-after-update` after a Hyprland upgrade.                                                                             |
| pacman.d/hooks/95-grub-install.hook      | Reinstalls GRUB and rebuilds its menu when the `grub` package is installed or upgraded.                                          |
| pacman.d/hooks/00-snapshot.hook          | Takes a snapshot before any package change, and stops the change if the snapshot fails.                                          |
| plymouth/plymouthd.conf                  | Selects `ds3` as the boot splash. It also needs the `plymouth` mkinitcpio hook and `splash` on the kernel line.                  |
| sddm.conf.d/10-theme.conf                | Selects `orbital` as the login theme.                                                                                            |
| sysctl.d/99-sysrq.conf                   | Turns on all SysRq keys for recovering from a freeze.                                                                            |
| systemd/logind.conf                      | Makes the system ignore the power button and closing the lid.                                                                    |
| systemd/system/bluetooth-unblock.service | Unblocks Bluetooth and powers it on at boot.                                                                                     |
| systemd/system/snap-boot.service         | Takes a snapshot at every boot.                                                                                                  |
| systemd/system/snap-timer.service        | Takes a timed snapshot when the timer calls it.                                                                                  |
| systemd/system/snap-timer.timer          | Runs `snap-timer.service` every 30 minutes.                                                                                      |
| udev/rules.d/51-brokkr-samsung.rules     | Lets you access Samsung USB devices without root, for flashing with Brokkr.                                                      |
| udev/rules.d/70-attackshark.rules        | Lets OpenMouse access the Attack Shark mouse without root.                                                                       |

# ==🟠connecting to wifi==

```sh
nmcli device wifi connect "wifi ssid" password "password"
```

# ==🟠enabling multilib==

```sh
sudo nvim /etc/pacman.conf
```

- uncomment these two lines:

```sh
[multilib]
Include = /etc/pacman.d/mirrorlist
```

```sh
sudo pacman -Syu
```

# ==🟠compiling paru from source==

```sh
git clone https://aur.archlinux.org/paru.git
```

```sh
cd paru
```

```sh
makepkg -si
```

# ==🟠installing essential packages for a working hyprland==

```sh
sudo pacman -S pipewire pipewire-pulse pipewire-jack pipewire-alsa wireplumber pavucontrol wiremix lib32-mesa lib32-vulkan-icd-loader lib32-libglvnd lib32-alsa-plugins lib32-libpulse hyprland uwsm sddm hyprlock hyprsunset hyprpolkitagent qt5-wayland qt6-wayland xdg-desktop-portal-hyprland xdg-user-dirs swaync grim slurp wl-clipboard cliphist bluez bluez-utils bluetui impala brightnessctl swayosd power-profiles-daemon nautilus gvfs-mtp dolphin kitty btrfs-progs cava fuse3 noto-fonts noto-fonts-emoji ttf-nerd-fonts-symbols ttf-font-awesome ttf-jetbrains-mono-nerd cava network-manager-applet tumbler playerctl python-colorthief syncthing jq hypridle hyprpm qt5ct qt6ct kvantum git-filter-repo hyprsunset skwd-wall-v2-bin skwd-lens-bin quickshell qt6-shadertools inter-font qt6-imageformats imagemagick qt6-multimedia-ffmpeg qt6-declarative qt6-svg wf-recorder hyprpicker inotify-tools libnotify zenity rsync wtype upower papirus-icon-theme polkit keyd grub-btrfs snapper ttf-material-symbols-variable woff2-font-awesome grub efibootmgr snapper grub-btrfs inotify-tools arch-install-scripts plymouth exfatprogs xdg-utils wl-clipboard
```

```sh
paru -S vicinae-bin zen-browser-bin whatsapp-linux-desktop-bin waybar-cava mpvpaper wttrbar wlogout waypaper libinput-gestures obsidian-bin linux-wallpaperengine-git snappy-switcher qt6-base qt6-declarative qt6-shadertools qt6-multimedia qt6-multimedia-ffmpeg qt6-quick3d qt6-5compat qt6-svg qt6-imageformats jq upower power-profiles-daemon brightnessctl ddcutil wtype wl-clipboard inotify-tools libnotify curl matugen inter-font ttf-material-symbols-variable ttf-jetbrains-mono-nerd otf-space-grotesk tesseract tesseract-data-eng gpu-screen-recorder ffmpeg socat qrencode iw iwd zbar python
```

# ==🟠installing mac San Francisco Pro font==

```sh
(set -e; sudo pacman -S --needed 7zip libarchive curl; cd "$(mktemp -d)"; curl -fLO https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg; 7z x -y SF-Pro.dmg >/dev/null; 7z x -y "$(find . -name '*.pkg' | head -1)" -opkg >/dev/null; bsdtar -xf "$(find pkg -name 'Payload*' | head -1)"; mkdir -p ~/.local/share/fonts; find . -name '*.?tf' -exec cp {} ~/.local/share/fonts/ \; ; fc-cache -f; fc-list : family | grep 'SF Pro' | sort -u)
```

```sh
gsettings set org.gnome.desktop.interface font-name 'SF Pro Text 11'
```
# ==🟠starting essential services==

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

# ==🟠setuping a working obsidian vault==

- copy or clone the ==🟣hypr, kitty, nvim, waybar, wlogout== folders to the ==🟣~/.config== dir
- `reboot`
- type ==🟣syncthing== in the terminal
- copy the obsidian vault folder from my phone to the laptop storage
- set up the obsidian folder syncthing settings
- test its working in send/receive
- proceed the following

# ==🟠installing additional apps and packages==

```sh
sudo pacman -S ffmpeg mpv awww fzf yazi zoxide rclone btop ffmpegthumbnailer speech-dispatcher python-pipx python-pip man-db man-pages gdb clang testdisk android-tools unzip tree flatpak kdeconnect docker docker-compose imv sushi ollama nodejs npm lsd veracrypt steam gparted cmatrix nvtop mpv obs-studio scrcpy torbrowser-launcher mangohud baobab qbittorrent wine winetricks libvirt qemu-full virt-manager virt-viewer libvirt dnsmasq ebtables iptables-nft swtpm edk2-ovmf virt-install qemu-img libosinfo guestfs-tools tauon-music-box gimp gnome-software flatpak nwg-look qt5ct qt6ct gnome-themes-extra dconf xdg-desktop-portal-gtk adw-gtk-theme gnome-tweaks gnome-control-center extension-manager gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly gst-libav sushi zsh zsh-autosuggestions zsh-completions zsh-doc zsh-history-substring-search zsh-lovers zsh-syntax-highlighting zshdb discord stremio arch-install-scripts python-gobject libadwaita python-cryptography python-evdev wl-clipboard libpulse sshfs gtk4-layer-shell scrcpy android-tools android-udev wayvnc freerdp lazygit zellij bat 
```

```sh
paru -S rclone fuse3 syncthingtray metadata-cleaner hypnotix waydroid freedownloadmanager ventoy-bin neofetch fastfetch mission-center angrysearch cpu-x kdiskmark geforcenow-electron-bin an-anime-game-launcher-bin goverlay peaclock localsend-bin lutris sklauncher-bin jdk25-openjdk xclicker pacseek-bin qdiskinfo cpio cmake meson gcc lavat-git fetch-git vencord-installer telegram-desktop-bin pipes.sh ryzenadj wine brokkr-flash-appimage stremio
```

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
flatpak install flathub -y io.github.kolunmi.Bazaar org.gnome.Maps org.vinegarhq.Sober com.usebottles.bottles com.github.tchx84.Flatseal org.gnome.Loupe com.jeffser.Alpaca com.github.tenderowl.frog de.schmidhuberj.tubefeeder com.rafaelmardojai.Blanket io.bassi.Amberol io.github.seadve.Mousai org.gnome.Music org.gnome.Showtime org.gnome.clocks org.gnome.Snapshot org.gnome.Calendar org.gnome.Calculator org.nickvision.tubeconverter app.twintaillauncher.ttl org.kde.kdenlive io.github.zarestia_dev.rclone-manager dev.vencord.Vesktop 

```

# ==🟣caelestia connect

```sh
git clone https://github.com/KingSahil/caelestia-connect
```

```sh
cd caelestia-connect
./install.sh
```

# ==🟠installing hyprland plugins==

```sh
hyprpm update
```

# ==🟣hymission==

```sh
hyprpm add https://github.com/gfhdhytghd/hymission
```

```sh
hyprpm enable hymission
```

# ==🟣scroll overview==

```sh
hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
```

```sh
hyprpm enable scrolloverview
```

# ==🟣hypr dynamic cursor==

```sh
hyprpm add https://github.com/virtcode/hypr-dynamic-cursors
```

```sh
hyprpm enable dynamic-cursors
```

# ==🟠applying dark theme and mac os theme==

- [!] run them in the right order

### ==🟣mac os tahoe dark theme and icons==

* copy Tahoe-Dark-Orange from the repo's root/Home/.themes/Tahoe-Dark-Orange to ~/.themes/Tahoe-Dark-Orange
* copy ==🟣.gtkrc-2.0== from the repo's ==🟣root/Home/.gtkrc-2.0== to ==🟣~/.gtkrc-2.0==
- copy ==🟣gtk-3.0== from the repo's ==🟣root/Home/.config/gtk-3.0== to ==🟣~/.config/gtk-3.0==
- copy ==🟣gtk-4.0== from the repo's ==🟣root/Home/.config/gtk-4.0== to ==🟣~/.config/gtk-4.0==
- copy ==🟣root/Home/.local/share/icons/MacOS-Like-Dark== to ==🟣~/.local/share/icons/MacOS-Like-Dark==
* copy ==🟣qt5ct== from the repo's ==🟣root/Home/.config/qt5ct== to ==🟣~/.config/qt5ct==
* copy ==🟣qt6ct== from the repo's ==🟣root/Home/.config/qt6ct== to ==🟣~/.config/qt6ct==
### ==🟣dark theme==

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

```sh
nvim ~/.config/xdg-desktop-portal/hyprland-portals.conf
```

- add these lines:

```sh
[preferred]
default=hyprland;gtk
org.freedesktop.impl.portal.Settings=gtk
```

# ==🟠twilight cursor==

- copy ==🟣Twilight-cursors== from the repo's ==🟣root/usr/share/icons/Twilight-cursors== to ==🟣/usr/share/icons/Twilight-cursors== (needs sudo)
- copy ==🟣Twilight-svg== from the repo's ==🟣root/Home/.local/share/icons/Twilight-svg== to ==🟣~/.local/share/icons/Twilight-svg==
- copy ==🟣environment== from the repo's ==🟣root/etc/environment== to ==🟣/etc/environment== (needs sudo)
- the magnify settings are already in ==🟣lookandfeel.lua==, which comes with the ==🟣hypr== folder

```sh
gsettings set org.gnome.desktop.interface cursor-theme 'Twilight-cursors'
```

`reboot`
# ==🟠oh my zsh==

```sh
sudo usermod -s /usr/bin/zsh $USER
```

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

```sh
nvim ~/.zshrc
```

- paste these at the very bottom:

```sh
# --- Load Arch System Plugins & Functions ---
fpath=(/usr/share/zsh/site-functions $fpath)
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Syntax Highlighting MUST be loaded last
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
```

```sh
zsh
```

```sh
source ~/.zshrc
```

`reboot`

# ==🟠powerlevel10k==

```sh
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
```

# ==🟠cachy os repo==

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
cd
```

```sh
rm -rf cachyos-repo cachyos-repo.tar.xz
```

```sh
sudo pacman -Syu
```

```sh
grep -n "^\[" /etc/pacman.conf
```

# ==🟠cachy os kernel and scheduler==

### ==🟣kernel==

```sh
sudo pacman -S linux-cachyos linux-cachyos-headers
```

### ==🟣scheduler==

```sh
sudo pacman -S scx-scheds scx-tools
```

```sh
sudo mkdir -p /etc/scx_loader
```

```sh
sudo cp /usr/share/scx_loader/config.toml /etc/scx_loader/config.toml
```

```sh
sudo nvim /etc/scx_loader/config.toml
```

- paste these two lines:

```sh
default_sched = "scx_bpfland"
default_mode = "Gaming"
```

```sh
sudo systemctl enable --now scx_loader.service
```

### ==🟣grub default cachy os kernel==

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

- locate the cachy os kernel boot menu entry first:

```sh
grep menuentry /boot/grub/grub.cfg
```

```sh
sudo nvim /etc/default/grub
```

- delete these 2 lines if there any:

```sh
GRUB_DEFAULT=saved
GRUB_SAVEDEFAULT=true
```

- paste the cachy os kernel boot menu entry u found:

```sh
GRUB_DEFAULT="Advanced options for Arch Linux>Arch Linux, with Linux linux-cachyos"
```

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

# ==🟠macshell==

- copy all the macshell folders/files from your repo to their correct places
- now make the symlinks from the files in ==🟣~/.local/share/macshell/bin/

```sh
mkdir -p ~/.local/bin
ln -sf ~/.local/share/macshell/bin/macshell-start ~/.local/bin/
chmod +x ~/.local/share/macshell/bin/* ~/.local/bin/*
```

# ==🟠hibernation==

* copy default/grub from the repo's root/etc/default/grub to /etc/default/grub (needs sudo)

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

# ==🟠snapshots

- make sure ==🟣0-snapshot.hook== is not in ==🟣/etc/pacman.d/hooks/00-snapshot.hook== yet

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

- only now, put ==🟣00-snapshot.hook== inside ==🟣/etc/pacman.d/hooks/==, then:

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

## ==🟣usage:

```sh
sudo snap-take manual          # take a snapshot
```

```sh
sudo snapper -c root list      # list snapshots
```

- when something breaks, run ==🟣sudo btrfs-rollback N==, where ==🟣N== is the snapshot's number, then reboot. that's the only step that makes a snapshot permanent

# ==🟠systemd==

- copy ==🟣bluetooth-unblock.service== from the repo's ==🟣root/etc/systemd/system/== to ==🟣/etc/systemd/system==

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
sudo systemctl enable --now keyd
```

```sh
sudo nvim /etc/systemd/logind.conf 
```

- uncomment or add these lines:

```sh
HandlePowerKey=ignore
HandlePowerKeyLongPress=ignore
HandleLidSwitch=ignore
```

`reboot`

# ==🟠additional configs==

### ==🔴libinput 4 fingers down to mute==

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

### ==🔴open folders in gtk==

```sh
mkdir -p ~/.config/xdg-desktop-portal
```

```sh
nvim ~/.config/xdg-desktop-portal/hyprland-portals.conf
```

- add this line:

```sh
org.freedesktop.impl.portal.FileChooser=gtk
```

```sh
systemctl --user restart xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
```

```sh
xdg-mime default org.gnome.Nautilus.desktop inode/directory
```

### ==🔴openmouse permission==

```sh
   echo 'SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d57", TAG+="uaccess"' | sudo tee /etc/udev/rules.d/70-attackshark.rules
   sudo udevadm control --reload-rules
   sudo udevadm trigger
```

### ==🔴waydroid wifi==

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

### ==🔴brokkr==

```sh
sudo tee /etc/udev/rules.d/51-brokkr-samsung.rules <<'EOF'
SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", MODE="0660", TAG+="uaccess"
EOF
```

```sh
sudo udevadm control --reload-rules
```

```sh
sudo udevadm trigger
```

# ==🔴git==

```sh
ssh-keygen -t ed25519 -C ""
```

```sh
git config --global user.name "aerethium"
```

```sh
git config --global user.email "302626587+aerethium@users.noreply.github.com"
```

# ==🔴grubsouls

- copy all grub needed assests, themes, fonts, files and folders in place from repo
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


---

- [l] linked to: [[hyprland dotfiles.idx]]
