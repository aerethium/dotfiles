
#formating_partition
- lsblk
- cfdisk /dev/nvme0n1
- mkfs.btrfs /dev/nvme(root part)
- mount /dev/nvme(root part) /mnt
- cd /mnt
- btrfs subvolume create @
- btrfs subvolume create @home
- cd
- pwd
- umount /mnt
- mount -o noatime,ssd,compress=zstd,space_cache=v2,discard=async,subvol=@ /dev/nvme(root part) /mnt
- mkdir /mnt/home
- mount -o noatime,ssd,compress=zstd,space_cache=v2,discard=async,subvol=@home /dev/nvme(root part) /mnt/home
- btrfs subvolume list /mnt
- mkfs.fat -F32 /dev/nvme(efi part)
- mkswap /dev/nvme(swap part)
- swapon /dev/nvme(swap part)
- mkdir /mnt/boot
- mount /dev/nvme(efi part) /mnt/boot
- lsblk
- lsblk -f

#connect_to_wifi
- iwctl station wlan0 scan
- iwctl station wlan0 get-networks
- iwctl --passphrase 'password' station wlan0 connect 'wifi ssid'

#linux_firmware
- pacstrap /mnt base linux linux-firmware
- genfstab -U /mnt > /mnt/etc/fstab
- arch-chroot /mnt

#arch_chrooting
- passwd
- ln -sf /usr/share/zoneinfo/Africa/Casablanca /etc/localtime
- hwclock --systohc
- echo "KEYMAP=us" > /etc/vconsole.conf
- pacman -S nvim
- nvim /etc/locale.gen
- uncomment: en_US.UTF-8 UTF-8
- locale-gen
- echo "LANG=en_US.UTF-8" > /etc/locale.conf
- echo "user name" > /etc/hostname
- pacman -S grub efibootmgr sudo nvim  networkmanager git base-devel os-prober
- systemctl enable NetworkManager.service

#grub
- grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
- nvim /etc/default/grub
- GRUB_TIMEOUT=5 from 5 to 7
- add this line:
- GRUB_DISABLE_OS_PROBER=false
- grub-mkconfig -o /boot/grub/grub.cfg

#final_touches
- useradd -m -G wheel -s /bin/bash user name
- passwd user name
- EDITOR=nvim visudo
- uncomment this line: %wheel ALL=(ALL:ALL) ALL, its under: uncomment to allow members of group wheel to execute any commande
- usermod -aG audio,video,storage user name
- su user name
- sudo pacman -Syyu
- exit
- exit
- umount -R /mnt
- reboot








