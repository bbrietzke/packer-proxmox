proxmox_api_url             = "https://pve.faultycloud.xyz/api2/json"
proxmox_api_token_id        = "root@pam!packer"
proxmox_api_token_secret    = "df8bf184-cd92-4053-9312-2a4c88e261f3"
proxmox_node                = "PVE00"

root_password               = "password"
timezone                    = "US/Chicago"

ssh_public_key              = "SSH_KEY"

vm_cores                    = "2"
vm_memory                   = "8192"
vm_disk_size                = "8G"
vm_storage_pool             = "pool0"
vm_disk_format              = "raw"
cpu_type                    = "x86-64-v3"

iso_storage_pool            = "local:iso"

ubuntu_iso                  = "local:iso/ubuntu-26.04.1-live-server-amd64.iso"
ubuntu26_iso                = "local:iso/ubuntu-26.04.1-live-server-amd64.iso"
rocky_iso                   = "local:iso/Rocky-10.2-x86_64.iso"
centos_iso                  = "local:iso/CentOS-Stream-10-latest-x86_64-dvd1.iso"
alma_iso                    = "local:iso/AlmaLinux-10.2-x86_64-minimal.iso"
arch_iso                    = "local:iso/archlinux-2026.08.01-x86_64.iso"