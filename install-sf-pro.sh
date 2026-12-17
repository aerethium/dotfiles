#!/usr/bin/env bash
set -e
sudo pacman -S --needed --noconfirm 7zip libarchive curl qt6-5compat
cd "$(mktemp -d)"
curl -fLO https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg
7z x -y SF-Pro.dmg >/dev/null
7z x -y "$(find . -name '*.pkg' | head -1)" -opkg >/dev/null
bsdtar -xf "$(find pkg -name 'Payload*' | head -1)"
mkdir -p ~/.local/share/fonts
find . -name '*.?tf' -exec cp {} ~/.local/share/fonts/ \;
fc-cache -f
