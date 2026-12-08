proxmox_api_url             = "https://proxmox.example.com:8006/api2/json"
proxmox_api_token_id        = "root@pam!packer"
proxmox_api_token_secret    = "00000000-0000-0000-0000-000000000000"
proxmox_node                = "pve"

root_password               = "CHANGE_ME"
windows_admin_password      = "CHANGE_ME_Complex1!"
timezone                    = "US/Chicago"

ssh_public_key              = "SSH_KEY"

vm_cores                    = "2"
vm_memory                   = "8192"
vm_disk_size                = "8G"
vm_storage_pool             = "pool-ssd"
vm_disk_format              = "raw"
cpu_type                    = "x86-64-v3"

iso_storage_pool            = "local:iso"

ubuntu_iso                  = "local:iso/ubuntu-26.04.1-live-server-amd64.iso"
ubuntu26_iso                = "local:iso/ubuntu-26.04.1-live-server-amd64.iso"
rocky_iso                   = "local:iso/Rocky-10.3-aarch64-minimal.iso"
centos_iso                  = "local:iso/CentOS-Stream-10-latest-x86_64-dvd1.iso"
alma_iso                    = "local:iso/AlmaLinux-10.3-x86_64-minimal.iso"
arch_iso                    = "local:iso/archlinux-2026.12.01-x86_64.iso"
windows2025_iso             = "local:iso/26100.32230.260111-0550.lt_release_svc_refresh_SERVER_EVAL_x64FRE_en-us.iso"
virtio_iso                  = "local:iso/virtio-win-0.1.302.iso"
