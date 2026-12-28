# Setup scripts

The [Hyprland setup guide](../hyprland_setup.md) as scripts. Arch must already be installed ([install guide](../arch_install.md)). They run from any location; `root/` in the repo maps to `/`.

| Script | Run it from | What it does |
| :--- | :--- | :--- |
| `1-desktop.sh` | New system TTY, as your user | Installs packages, configs, themes, shell, CachyOS kernel and hibernation. |
| `2-plugins-boot.sh` | Kitty inside Hyprland | Builds the plugins and moves `/boot` off the EFI partition. |
| `3-finish.sh` | After the next reboot | Sets up snapshots, boot splash, services and extras. |

## Usage
You need a minimal Arch with btrfs, GRUB, the EFI partition on `/boot` and a swap partition. Connect to Wi-Fi, then:
```sh
sudo pacman -S git
git clone https://github.com/aerethium/dotfiles.git
bash dotfiles/scripts/1-desktop.sh
```
All three launch commands, in order:
```sh
cd dotfiles
bash scripts/1-desktop.sh        # from the TTY, as your user (not sudo)
bash scripts/2-plugins-boot.sh   # after the 1st reboot, from kitty inside Hyprland
bash scripts/3-finish.sh         # after the 2nd reboot, from kitty inside Hyprland
```
To launch them as `./scripts/<name>` instead, make them executable once:
```sh
chmod +x scripts/*.sh
```

## Warnings
- **No backups are made of the files that get replaced.** The only copies kept are `/root/boot-backup` and `/etc/mkinitcpio.conf.bak`, from the `/boot` move.
- Replaced: your shell files (`.zshrc`, `.bashrc`, `.p10k.zsh`), matching files in `~/.config` and `~/.local`, and system files such as `/etc/default/grub`, `/etc/environment`, `/etc/pam.d/{sddm,sudo,hyprlock}` and `/etc/systemd/logind.conf`.
- These are my settings for my laptop: the Casablanca time zone, AMD kernel flags, a Goodix fingerprint driver and OS prober turned off (other systems disappear from the GRUB menu). Read the scripts before running them.

## What to expect
- Package managers still ask for confirmation and passwords.
- Some commands appear on a `$` prompt: edit them, then press Enter.
- A script stops at the first error. Fix the cause before rerunning; not every step is safe to run twice, so you may need to delete the lines already done.

## Why three scripts
Each one ends where a reboot matters: to boot the new kernel and get a Hyprland session, and to check the new `/boot` layout before its old files are deleted. The other reboots in the guide are left out because the next one covers them.
