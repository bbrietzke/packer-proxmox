#!/bin/bash
set -e

# 1. Partitioning (Simple MBR/BIOS for simplicity, /dev/sda)
sed -e 's/\s*\([\+0-9a-zA-Z]*\).*/\1/' << EOF | fdisk /dev/sda
  o # clear the in-memory partition table
  n # new partition
  p # primary partition
  1 # partition number 1
    # default - start at beginning of disk
    # default - use entire disk
  w # write changes
EOF

# 2. Format and Mount
mkfs.ext4 /dev/sda1
mount /dev/sda1 /mnt

# 3. Install Base Systems
pacstrap /mnt base linux linux-firmware networkmanager cloud-init qemu-guest-agent openssh sudo

# 4. Generate fstab
genfstab -U /mnt >> /mnt/etc/fstab

# 5. Chroot configuration
arch-chroot /mnt /bin/bash <<EOF
# Set timezone
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
hwclock --systohc

# Network configuration
echo "arch-template" > /etc/hostname
systemctl enable NetworkManager

# Enable Guest Agent and SSH
systemctl enable qemu-guest-agent
systemctl enable sshd

# Configure SSH daemon to temporarily allow root login for packer
echo "PermitRootLogin yes" >> /etc/ssh/sshd_config

# Set root password matching the packer file
echo "root:archpassword" | chpasswd

# Install and configure Grub bootloader
pacman -S --noconfirm grub
grub-install --target=i386-pc /dev/sda
grub-mkconfig -o /boot/grub/grub.cfg

# Force Cloud-Init to optimize for Proxmox hardware discovery
mkdir -p /etc/cloud/cloud.cfg.d/
echo "datasource_list: [ NoCloud, ConfigDrive ]" > /etc/cloud/cloud.cfg.d/90_dpkg.cfg
EOF

# 6. Unmount and finish (Packer takes over via SSH after reboot)
umount -R /mnt


echo "Installation complete. Handing control back to Packer..."
systemd-run --on-active=5 systemctl reboot