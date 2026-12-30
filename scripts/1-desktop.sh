#!/usr/bin/env bash
# 1: packages, configs, theme, shell, CachyOS kernel, hibernation
set -e
cd "$(dirname "$(readlink -f "$0")")/.."
[ "$EUID" -ne 0 ] || { echo "run as your user, not root"; exit 1; }

# puts the command on the prompt: edit it, then press enter
ask() { local c; echo; read -e -r -i "$1" -p '$ ' c; until eval "$c"; do read -e -r -i "$c" -p "failed, retry: " c; done; }

sudo pacman -S --needed neovim networkmanager git base-devel rust cargo python
ping -c1 -W3 archlinux.org >/dev/null || ask 'nmcli device wifi connect "wifi ssid" password "password"'

# multilib
sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
sudo pacman -Syu

# paru
command -v paru >/dev/null || (
  cd ~
  [ -d paru ] || git clone https://aur.archlinux.org/paru.git
  cd paru
  makepkg -si
)

# packages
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

pipx ensurepath
pipx install norminette
pipx install tldr
export PATH="$HOME/.local/bin:$PATH"
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak update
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

# caelestia connect
(
  cd ~
  [ -d caelestia-connect ] || git clone https://github.com/KingSahil/caelestia-connect
  cd caelestia-connect
  ./install.sh
)

# San Francisco Pro font
(set -e; sudo pacman -S --needed 7zip libarchive curl; cd "$(mktemp -d)"; curl -fLO https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg; 7z x -y SF-Pro.dmg >/dev/null; 7z x -y "$(find . -name '*.pkg' | head -1)" -opkg >/dev/null; bsdtar -xf "$(find pkg -name 'Payload*' | head -1)"; mkdir -p ~/.local/share/fonts; find . -name '*.?tf' -exec cp {} ~/.local/share/fonts/ \; ; fc-cache -f; fc-list : family | grep 'SF Pro' | sort -u)
gsettings set org.gnome.desktop.interface font-name 'SF Pro Text 11'

# desktop configs
mkdir -p ~/home ~/Projects ~/Pictures/Screenshots ~/.config ~/.local/bin ~/.local/lib ~/.local/share
cp -a root/Home/.config/{hypr,kitty,lazygit,nvim,btop,nvtop,lsd,fontconfig,swaync,snappy-switcher,skwd-wall-v2} ~/.config/
cp -a root/Home/.config/libinput-gestures.conf ~/.config/
cp -a root/Home/bar-fork ~/
cp -a root/Home/.local/lib/. ~/.local/lib/
cp -a root/Home/.config/{ryoku,quickshell} ~/.config/
cp -a root/Home/.local/share/ryoku ~/.local/share/
ln -sfn ~/bar-fork/ryoku/shell/quickshell/ryoshot ~/.config/quickshell/ryoshot
cp -a root/Home/.local/bin/. ~/.local/bin/
cp -a root/Home/.local/share/easyeffects ~/.local/share/

# login theme and services
sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
sudo cp -r root/usr/share/sddm/themes/orbital /usr/share/sddm/themes/
sudo install -Dm644 root/etc/sddm.conf.d/10-theme.conf /etc/sddm.conf.d/10-theme.conf
sudo systemctl enable sddm bluetooth power-profiles-daemon
systemctl --user enable --now pipewire pipewire-pulse wireplumber
systemctl --user enable syncthing
systemctl --user start syncthing
fc-cache -fv
sudo loginctl enable-linger "$USER"

# theme and icons
mkdir -p ~/.themes ~/.local/share/icons
cp -a root/Home/.themes/Tahoe-Dark-Orange ~/.themes/
cp -a root/Home/.gtkrc-2.0 ~/
cp -a root/Home/.config/{gtk-3.0,gtk-4.0,qt5ct,qt6ct,nwg-look} ~/.config/
cp -a root/Home/.local/share/icons/MacOS-Like-Dark ~/.local/share/icons/
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Tahoe-Dark-Orange'
gsettings set org.gnome.desktop.interface icon-theme 'MacOS-Like-Dark'
mkdir -p ~/.config/xdg-desktop-portal
printf '%s\n' '[preferred]' 'default=hyprland;gtk' 'org.freedesktop.impl.portal.Settings=gtk' > ~/.config/xdg-desktop-portal/hyprland-portals.conf

# cursor
sudo cp -r root/usr/share/icons/Twilight-cursors /usr/share/icons/
cp -a root/Home/.local/share/icons/Twilight-svg ~/.local/share/icons/
sudo install -Dm644 root/etc/environment /etc/environment
gsettings set org.gnome.desktop.interface cursor-theme 'Twilight-cursors'

# zsh
sudo usermod -s /usr/bin/zsh "$USER"
[ -d ~/.oh-my-zsh ] || sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
p10k="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
[ -d "$p10k" ] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k"
cp -a root/Home/{.zshrc,.p10k.zsh,.bashrc} ~/

# fingerprint
sudo install -m644 root/etc/pam.d/{sddm,sudo,hyprlock} /etc/pam.d/
ask 'fprintd-enroll -f right-index-finger'
ask 'fprintd-enroll -f left-index-finger'
ask 'fprintd-enroll -f right-thumb'

# CachyOS repo, kernel, scheduler
(
  cd "$(mktemp -d)"
  /lib/ld-linux-x86-64.so.2 --help | grep supported
  curl https://mirror.cachyos.org/cachyos-repo.tar.xz -o cachyos-repo.tar.xz
  tar xvf cachyos-repo.tar.xz
  cd cachyos-repo
  sudo ./cachyos-repo.sh
)
sudo pacman -Syu
grep -n "^\[" /etc/pacman.conf
sudo pacman -S linux-cachyos linux-cachyos-headers
sudo pacman -S scx-scheds scx-tools
sudo mkdir -p /etc/scx_loader
sudo cp /usr/share/scx_loader/config.toml /etc/scx_loader/config.toml
sudo sed -i '/^default_\(sched\|mode\) *=/d' /etc/scx_loader/config.toml
sudo sed -i '1i default_sched = "scx_bpfland"\ndefault_mode = "Gaming"' /etc/scx_loader/config.toml
sudo systemctl enable --now scx_loader.service

# default boot entry
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo grep menuentry /boot/grub/grub.cfg
echo 'check the linux-cachyos entry name above, edit if it differs:'
ask "sudo sed -i -e '/^GRUB_SAVEDEFAULT=/d' -e 's|^GRUB_DEFAULT=.*|GRUB_DEFAULT=\"Advanced options for Arch Linux>Arch Linux, with Linux linux-cachyos\"|' /etc/default/grub"
sudo grub-mkconfig -o /boot/grub/grub.cfg

# macshell
cp -a root/Home/.config/{hypr-macshell,macbar,macdock,maclock,macshell,macwidgets} ~/.config/
cp -a root/Home/.local/share/{macshell,sounds} ~/.local/share/
ln -sf ~/.local/share/macshell/bin/macshell-start ~/.local/bin/
chmod +x ~/.local/share/macshell/bin/* ~/.local/bin/*

# files that point to /home/aerethium
if [ "$HOME" != /home/aerethium ]; then
  grep -rIlZ /home/aerethium ~/.config ~/.local/share/macshell ~/.zshrc ~/.bashrc ~/.gtkrc-2.0 |
    xargs -0 -r sed -i "s|/home/aerethium|$HOME|g"
fi

# hibernation
sudo install -m644 root/etc/default/grub /etc/default/grub
sudo sed -i 's/ resume=UUID=[^ "]*//' /etc/default/grub
SWAP_UUID=$(lsblk -rno UUID,FSTYPE | awk '$2=="swap"{print $1}')
echo "$SWAP_UUID"
grep -q 'resume=' /etc/default/grub || sudo sed -i "s|^\(GRUB_CMDLINE_LINUX_DEFAULT=\"[^\"]*\)\"|\1 resume=UUID=$SWAP_UUID\"|" /etc/default/grub
echo 'w /sys/power/image_size - - - - 0' | sudo tee /etc/tmpfiles.d/hibernation_image_size.conf
grep -qE '^HOOKS=.*(resume|systemd)' /etc/mkinitcpio.conf || sudo sed -i '/^HOOKS=/s/filesystems/& resume/' /etc/mkinitcpio.conf
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg

echo 'Done. Reboot, log into Hyprland, then run 2-plugins-boot.sh'
ask 'sudo reboot'
