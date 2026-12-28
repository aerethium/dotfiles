# Arch installation

> [!IMPORTANT]
> Replace the placeholders, such as `(root part)`, `(efi part)`, `(swap part)` and `username`, with your own values before running a command.

## Formatting and partitioning

```sh
lsblk
cfdisk /dev/nvme0n1
```

```sh
mkfs.btrfs /dev/nvme(root part)
mount /dev/nvme(root part) /mnt
cd /mnt
btrfs subvolume create @
btrfs subvolume create @home
cd
pwd
umount /mnt
```

```sh
mount -o noatime,ssd,compress=zstd,space_cache=v2,discard=async,subvol=@ /dev/nvme(root part) /mnt
mkdir /mnt/home
mount -o noatime,ssd,compress=zstd,space_cache=v2,discard=async,subvol=@home /dev/nvme(root part) /mnt/home
btrfs subvolume list /mnt
```

```sh
mkfs.fat -F32 /dev/nvme(efi part)
mkswap /dev/nvme(swap part)
swapon /dev/nvme(swap part)
mkdir /mnt/boot
mount /dev/nvme(efi part) /mnt/boot
lsblk
lsblk -f
```

## Connect to Wi-Fi

```sh
iwctl station wlan0 scan
iwctl station wlan0 get-networks
iwctl --passphrase 'password' station wlan0 connect 'wifi ssid'
```

## Base system and firmware

```sh
pacstrap /mnt base linux linux-firmware
genfstab -U /mnt > /mnt/etc/fstab
arch-chroot /mnt
```

## Inside the chroot

```sh
passwd
ln -sf /usr/share/zoneinfo/Africa/Casablanca /etc/localtime
hwclock --systohc
echo "KEYMAP=us" > /etc/vconsole.conf
pacman -S neovim
nvim /etc/locale.gen
```

Uncomment this line:

```text
en_US.UTF-8 UTF-8
```

```sh
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "username" > /etc/hostname
pacman -S grub efibootmgr sudo neovim networkmanager git base-devel os-prober
systemctl enable NetworkManager.service
```

## GRUB

```sh
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
nvim /etc/default/grub
```

Change `GRUB_TIMEOUT` from `5` to `7`, and add this line:

```text
GRUB_DISABLE_OS_PROBER=false
```

```sh
grub-mkconfig -o /boot/grub/grub.cfg
```

## Final touches

```sh
useradd -m -G wheel -s /bin/bash username
passwd username
EDITOR=nvim visudo
```

Uncomment this line, found under the comment about allowing members of group `wheel` to execute any command:

```text
%wheel ALL=(ALL:ALL) ALL
```

```sh
usermod -aG audio,video,storage username
su username
sudo pacman -Syyu
exit
exit
umount -R /mnt
reboot
```
