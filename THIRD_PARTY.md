# Third-party code and assets

This repo is a personal setup built on other people's work. My own files are MIT
(see `LICENSE`). Everything below keeps its original license; the license file is
in the same folder as the code. Where I changed upstream code, the changes are in
the git history of this repo.

| What | Where in this repo | Upstream | License | Notes |
|---|---|---|---|---|
| MacShell + MacLock | `root/Home/.config/quickshell/MacShell`, `MacLock`, `root/Home/.local/share/macshell`, `root/Home/.config/hypr-macshell` | [0-ss/MacShell](https://github.com/0-ss/MacShell) (license checked 2026-12-21) | MIT | Modified (small edits, own settings). Apple logo SVGs are Apple trademarks, not covered by the MIT. |
| Tahoe-Dark GTK theme | `root/Home/.themes/Tahoe-Dark`, `Tahoe-Dark-Orange` | [kayozxo/GNOME-macOS-Tahoe](https://github.com/kayozxo/GNOME-macOS-Tahoe) (license checked 2026-12-21) | MIT | `Tahoe-Dark-Orange` is an accent variant generated from it. |
| MacOS-Like icons | `root/Home/.local/share/icons/MacOS-Like-Dark`, `MacOS-Like-Light` | [Scrimas/MacOS-Like](https://github.com/Scrimas/MacOS-Like), built on [vinceliuice/MacTahoe-icon-theme](https://github.com/vinceliuice/MacTahoe-icon-theme) | GPL-3.0-or-later | `COPYING` and `AUTHORS` kept in each folder. Contains app icons that belong to their own projects. |
| Ryoku shell (fork) | `root/Home/bar-fork/ryoku`, `root/Home/.local/lib/qt6/qml/Ryoku`, `root/Home/.config/ryoku`, `root/Home/.local/share/ryoku` | [ryoku-dev/ryoku](https://github.com/ryoku-dev/ryoku) (license checked 2026-12-21) | GPL-3.0 | Modified. Ryoku's `NOTICE` (kept next to the fork) lists the projects it adapts, including Caelestia, DankMaterialShell (MIT), OkShell and iNiR. iNiR's extra terms are in `inir/NOTICE`. The compiled `.so` plugins come from Ryoku's source at the commit shown. |
| Orbital SDDM theme | `root/usr/share/sddm/themes/orbital` | [Rizmi/ryoku-orbital-clock-sddm](https://github.com/Rizmi/ryoku-orbital-clock-sddm) (license checked 2026-12-21) | GPL-3.0 | Modified (`Main.qml`). Font Outfit is OFL-1.1 (`font/OFL-Outfit.txt`). |
| grubsouls GRUB theme | `root/boot/grub/themes/grubsouls` | [PedroMMarinho/grubsouls-theme](https://github.com/PedroMMarinho/grubsouls-theme) (license checked 2026-12-21) | MIT | Dark Souls artwork belongs to FromSoftware / Bandai Namco and is not covered by the MIT. Iosevka Term Slab is OFL-1.1 (`assets/OFL-Iosevka.txt`). The Adobe Garamond font files in `assets/` and the compiled Garamond `.pf2` are Adobe's proprietary font, kept here for my personal setup; they are not covered by the MIT. |
| plymouth-ds3 boot splash | `root/usr/share/plymouth/themes/ds3` | [PedroMMarinho/plymouth-ds3](https://github.com/PedroMMarinho/plymouth-ds3) (license checked 2026-12-21) | MIT | Dark Souls III artwork and text belong to FromSoftware / Bandai Namco. The theme uses the FOT-Matisse Pro font (Fontworks Japan, proprietary), kept in `root/usr/share/fonts/OTF/` for my personal setup; it is not covered by the MIT. |
| skwd-wall settings | `root/Home/.config/skwd-wall-v2` | [liixini/skwd-wall](https://github.com/liixini/skwd-wall) | MIT | Only my own settings and templates. |
| caelestia-connect wrappers | `root/Home/.local/bin/caelestia-connect*` | [KingSahil/caelestia-connect](https://github.com/KingSahil/caelestia-connect) | GPL-3.0 | Small wrapper scripts only; the project itself is cloned at install time. |
| Twilight cursors | `root/usr/share/icons/Twilight-cursors`, `root/Home/.local/share/icons/Twilight-svg` | [yeyushengfan258/Twilight-Cursors](https://github.com/yeyushengfan258/Twilight-Cursors) (found via [gnome-look](https://www.gnome-look.org/p/1607387)) | GPL-3.0 | Xcursor and hyprcursor builds of this theme; license kept in each folder. |
| SF Pro font | not included | Apple | Proprietary | Downloaded from Apple during setup (see `hyprland_setup.md`). |

Apple, macOS, Tahoe and the Apple logo are trademarks of Apple Inc. This repo is
not affiliated with or endorsed by Apple, FromSoftware, or any project listed above.
