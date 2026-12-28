# Hyprland dotfiles

![screenshot 1](assets/screenshot1.png)

### 1. Installing Arch

[Arch installation guide](/arch_install.md)

### 2. Already on Arch?

- [Manual setup](/hyprland_setup.md)
- [Setup scripts](/scripts/README.md)

## Credits and licenses

My own configs and scripts are MIT (see [`LICENSE`](LICENSE)). This setup is built on
the work of others: MacShell, GNOME-macOS-Tahoe, MacOS-Like and MacTahoe icons, Ryoku
(with iNiR and others), the Orbital SDDM theme, and Pedro Marinho's grubsouls
and plymouth-ds3 themes. Each keeps its own license, placed next to its files. Full list
with links: [`THIRD_PARTY.md`](THIRD_PARTY.md).

## How it connects

Arrows read as "starts, runs or feeds". Labels show what triggers the step.

### Boot to desktop

```mermaid
flowchart LR
    grub["GRUB<br>/etc/default/grub<br>theme: grubsouls"] --> kernel["linux-cachyos<br>+ initramfs"]
    mkinit["99-ds3-plymouth.conf<br>Matisse font + config"] -->|packed into| kernel
    kernel --> ply["Plymouth<br>plymouthd.conf: ds3"]
    ply --> sddm["SDDM<br>10-theme.conf: orbital"]
    sddm --> hypr["Hyprland<br>hyprland.lua + modules/"]
```

### What starts with Hyprland

```mermaid
flowchart LR
    hypr["Hyprland"] --> auto["autostart.lua"]

    auto --> mstart["macshell-start"]
    env["macshell/env"] --> mstart
    mstart --> mac["MacShell<br>Spotlight, dock, widgets"]
    mac --> mscripts["hypr-macshell/scripts<br>wallpaper, game mode"]

    auto --> bar["ryoku-shell daemon"]
    bar --> barui["Ryoku bar<br>bar-fork/ + .config/ryoku/"]

    auto --> warm["ryoshot-warm"]
    warm --> shot["ryoshot screenshot tool<br>opens with SUPER+CTRL+S"]

    auto --> swaync["SwayNC"]
    swipes["4-finger swipes<br>libinput-gestures"] -->|open / close| swaync
    swaync -->|each notification| log["noti-log<br>~/Notifications"]
    shells["zsh and bash<br>hooks in .zshrc, .bashrc"] -->|each command| clog["cmd-log<br>~/Commands"]
```

### Wallpaper and lock screen

```mermaid
flowchart LR
    wkey["SUPER+SHIFT+W"] --> skwd["skwd-wall-v2"]
    repaint["skwd-login-repaint<br>at login, if needed"] --> skwd
    skwd -->|on change| sync["skwd-sync-awww"]
    sync --> awww["awww"]
    awww -->|wallpaper image| mac["MacShell"]
    awww -->|wallpaper image| lock["MacLock lock screen"]

    keyd["keyd<br>Super+L pressed together"] -->|sends SUPER+SHIFT+L| keys["keybindings.lua"]
    keys -->|lock-via-ipc.sh| lock
    idle["hypridle<br>before sleep"] --> lock
    lock -->|PAM: hyprlock| auth["password or fingerprint<br>pam_unix, pam_fprintd"]
    greet["SDDM login"] -->|PAM: sddm| auth
    sudo["sudo"] -->|PAM: sudo| auth
```

### Snapshots and updates

```mermaid
flowchart LR
    pacman["pacman"] -->|before any change| h0["00-snapshot.hook"]
    pacman -->|grub installed or upgraded| h95["95-grub-install.hook"]
    pacman -->|hyprland upgraded| hp["hyprpm.hook"]

    h0 --> take["snap-take"]
    boot["snap-boot.service<br>every boot"] --> take
    timer["snap-timer.timer<br>every 30 min"] --> tsvc["snap-timer.service"]
    tsvc --> take

    take --> snaps[("Snapper snapshots")]
    snaps -->|grub-btrfsd| menu["GRUB snapshot menu"]
    snaps -->|btrfs-rollback N| root["new root system"]
    root -->|reinstalls| grub["GRUB"]
    h95 -->|reinstalls| grub

    hp --> update["hyprpm-after-update"]
    update --> plugins["rebuilt plugins"]
```

## Files and their purposes

Paths are inside [`root/`](root), which mirrors the real filesystem. Click a path to open it.

### `/boot`

| Path | Purpose |
| :--- | :--- |
| [`grub/themes/grubsouls/`](root/boot/grub/themes/grubsouls) | The GRUB menu theme, turned on by `GRUB_THEME` in `/etc/default/grub`. |

### `/usr/lib`

| Path | Purpose |
| :--- | :--- |
| [`systemd/system-sleep/keyboard-power-wake.sh`](root/usr/lib/systemd/system-sleep/keyboard-power-wake.sh) | Runs before sleep so the built-in keyboard and power button can wake the laptop, while most other devices can't. |

### `/usr/local/bin`

| Path | Purpose |
| :--- | :--- |
| [`btrfs-rollback`](root/usr/local/bin/btrfs-rollback) | Makes a chosen snapshot the main system, keeps the old one as a backup and reinstalls GRUB. Run it as `btrfs-rollback <number>`; it expects the EFI partition on `/efi`. |
| [`hyprpm-after-update`](root/usr/local/bin/hyprpm-after-update) | Rebuilds Hyprland plugins and sends a notification with the result. `hyprpm.hook` runs it. |
| [`snap-take`](root/usr/local/bin/snap-take) | Takes a Snapper snapshot and keeps the last 10 of each type. The snapshot hook and services use it. |

### `/usr/share`

| Path | Purpose |
| :--- | :--- |
| [`fonts/OTF/FOT-Matisse-Pro.otf`](root/usr/share/fonts/OTF/FOT-Matisse-Pro.otf) | The font used on the `ds3` boot splash. |
| [`icons/Twilight-cursors/`](root/usr/share/icons/Twilight-cursors) | The mouse cursor for GTK and XWayland apps, set in the GTK configs and `environmentvariables.lua`. |
| [`plymouth/`](root/usr/share/plymouth) | Holds the `ds3` boot splash, selected by `plymouthd.conf`. |
| [`sddm/themes/orbital`](root/usr/share/sddm/themes/orbital) | The login screen theme, selected by `10-theme.conf`. |

### Home folder (`~`)

| Path | Purpose |
| :--- | :--- |
| [`bar-fork/assets/arch.svg`](root/Home/bar-fork/assets/arch.svg) | The logo on the bar, set in `.config/ryoku/brand.json`. |
| [`bar-fork/ryoku/shell/ipc/ryoku-shell`](root/Home/bar-fork/ryoku/shell/ipc/ryoku-shell) | The program that runs the bar, started by `autostart.lua`. |
| [`bar-fork/ryoku/shell/scripts/`](root/Home/bar-fork/ryoku/shell/scripts) | Helper programs for the bar. `ryoshot-warm` keeps the screenshot tool loaded so it opens faster. |
| [`bar-fork/ryoku/shell/quickshell/`](root/Home/bar-fork/ryoku/shell/quickshell) | The interface code for the bar and the screenshot tool. |
| [`.themes/Tahoe-Dark-Orange/`](root/Home/.themes/Tahoe-Dark-Orange) | The GTK and GNOME Shell theme, applied by `autostart.lua`. |
| [`.local/bin/noti-log`](root/Home/.local/bin/noti-log) | Saves every notification to `~/Notifications`. SwayNC runs it. |
| [`.local/bin/skwd-login-repaint`](root/Home/.local/bin/skwd-login-repaint) | Brings the wallpaper back after logging out and in again. Started by `autostart.lua`. |
| [`.local/bin/skwd-sync-awww`](root/Home/.local/bin/skwd-sync-awww) | Copies skwd's wallpaper to `awww`, so MacShell and the lock screen show the same one. skwd runs it on each change. |
| [`.local/lib/qt6/qml/Ryoku/`](root/Home/.local/lib/qt6/qml/Ryoku) | Ryoku's QML modules, used by the bar and the screenshot tool. |
| [`.local/share/easyeffects/output/live_eq.json`](root/Home/.local/share/easyeffects/output/live_eq.json) | The audio equalizer preset for EasyEffects. |
| [`.local/share/icons/MacOS-Like-Dark/`](root/Home/.local/share/icons/MacOS-Like-Dark) | The icon theme, applied by `autostart.lua`. |
| [`.local/share/icons/Twilight-svg/`](root/Home/.local/share/icons/Twilight-svg) | The cursor theme for Hyprland, selected in `/etc/environment`. |
| [`.local/share/macshell/`](root/Home/.local/share/macshell) | The scripts that install, start and update MacShell. |
| [`.local/share/sounds/macshell`](root/Home/.local/share/sounds/macshell) | MacShell's sounds, also used by the lock screen. |
| [`.config/hypr/`](root/Home/.config/hypr) | The Hyprland setup: startup apps, keys, rules, monitor, idle and night light. |
| [`.config/hypr-macshell/`](root/Home/.config/hypr-macshell) | MacShell's helper scripts for wallpapers and game mode. |
| [`.config/libinput-gestures.conf`](root/Home/.config/libinput-gestures.conf) | Four-finger swipes: down mutes, left opens notifications, right closes them. |
| [`.config/macbar/settings.json`](root/Home/.config/macbar/settings.json) | MacShell's main settings, also read by the lock screen. MacShell's own top bar is turned off here. |
| [`.config/macdock/settings.json`](root/Home/.config/macdock/settings.json) | The dock settings. |
| [`.config/macdock/pinned.json`](root/Home/.config/macdock/pinned.json) | The apps pinned to the dock. |
| [`.config/maclock/settings.json`](root/Home/.config/maclock/settings.json) | Lock screen setting for where the media player sits. |
| [`.config/macshell/env`](root/Home/.config/macshell/env) | Environment variables loaded before MacShell starts, such as the icon theme. |
| [`.config/macwidgets/settings.json`](root/Home/.config/macwidgets/settings.json) | Desktop widget settings. |
| [`.config/quickshell/MacShell/`](root/Home/.config/quickshell/MacShell) | MacShell's interface code. |
| [`.config/quickshell/MacLock/`](root/Home/.config/quickshell/MacLock) | The lock screen, opened by its `lock-via-ipc.sh`. |
| [`.config/quickshell/ryoshot`](root/Home/.config/quickshell/ryoshot) | A link to the screenshot tool in `bar-fork`. It points to `/home/aerethium`, so change it for another username. |
| [`.config/ryoku/`](root/Home/.config/ryoku) | Settings for the bar, its theme and the screenshot tool. |
| [`.local/bin/cmd-log`](root/Home/.local/bin/cmd-log) | Saves every command typed in zsh or bash to `~/Commands`. Hooks in `.zshrc` and `.bashrc` run it. |

### `/etc`

| File/folder's path | Purpose |
| --- | --- |
| [`default/grub`](root/etc/default/grub) | GRUB settings: theme, splash, resume from hibernation and the default kernel. Replace the `resume=UUID` with your own swap UUID. |
| [`environment`](root/etc/environment) | Sets the Hyprland cursor to `Twilight-svg` and the cursor sizes. |
| [`fonts/conf.d/00-matisse.conf`](root/etc/fonts/conf.d/00-matisse.conf) | Turns off smoothing for the Matisse font so it looks sharp on the boot splash. |
| [`keyd/default.conf`](root/etc/keyd/default.conf) | Pressing left Super and L at the same instant locks the screen, by sending `SUPER+SHIFT+L`. Needs the `keyd` service. |
| [`mkinitcpio.conf.d/99-ds3-plymouth.conf`](root/etc/mkinitcpio.conf.d/99-ds3-plymouth.conf) | Adds the Matisse font, its config and the text libraries to the boot image for the splash. |
| [`pacman.d/hooks/hyprpm.hook`](root/etc/pacman.d/hooks/hyprpm.hook) | Runs `hyprpm-after-update` after a Hyprland upgrade. |
| [`pacman.d/hooks/95-grub-install.hook`](root/etc/pacman.d/hooks/95-grub-install.hook) | Reinstalls GRUB and rebuilds its menu when the `grub` package is installed or upgraded. |
| [`pacman.d/hooks/00-snapshot.hook`](root/etc/pacman.d/hooks/00-snapshot.hook) | Takes a snapshot before any package change, and stops the change if the snapshot fails. |
| [`pam.d/sddm`](root/etc/pam.d/sddm) | PAM rules for the SDDM login screen. Accepts the password, or a fingerprint (10-second wait) if the password check fails, including on an empty Enter. A fingerprint login doesn't unlock the GNOME Keyring. Empty Enter also needs the change in Orbital's `Main.qml`. |
| [`pam.d/sudo`](root/etc/pam.d/sudo) | PAM rules for `sudo`. Asks for a fingerprint first and falls back to the password after 10 seconds or a failed scan. |
| [`pam.d/hyprlock`](root/etc/pam.d/hyprlock) | PAM rules for MacLock, the Quickshell lock screen, which uses this file even though hyprlock isn't run. Accepts the password, or a fingerprint (10-second wait) if the password check fails, including on an empty Enter. Empty Enter also needs the change in MacLock's `shell.qml`. |
| [`plymouth/plymouthd.conf`](root/etc/plymouth/plymouthd.conf) | Selects `ds3` as the boot splash. It also needs the `plymouth` mkinitcpio hook and `splash` on the kernel line. |
| [`sddm.conf.d/10-theme.conf`](root/etc/sddm.conf.d/10-theme.conf) | Selects `orbital` as the login theme. |
| [`sysctl.d/99-sysrq.conf`](root/etc/sysctl.d/99-sysrq.conf) | Turns on all SysRq keys for recovering from a freeze. |
| [`systemd/logind.conf`](root/etc/systemd/logind.conf) | Makes the system ignore the power button and closing the lid. |
| [`systemd/system/bluetooth-unblock.service`](root/etc/systemd/system/bluetooth-unblock.service) | Unblocks Bluetooth and powers it on at boot. |
| [`systemd/system/snap-boot.service`](root/etc/systemd/system/snap-boot.service) | Takes a snapshot at every boot. |
| [`systemd/system/snap-timer.service`](root/etc/systemd/system/snap-timer.service) | Takes a timed snapshot when the timer calls it. |
| [`systemd/system/snap-timer.timer`](root/etc/systemd/system/snap-timer.timer) | Runs `snap-timer.service` every 30 minutes. |
| [`udev/rules.d/51-brokkr-samsung.rules`](root/etc/udev/rules.d/51-brokkr-samsung.rules) | Lets you access Samsung USB devices without root, for flashing with Brokkr. |
| [`udev/rules.d/70-attackshark.rules`](root/etc/udev/rules.d/70-attackshark.rules) | Lets OpenMouse access the Attack Shark mouse without root. |
