packer {
  required_plugins {
    name = {
      version = "~> 1.2.3"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

source "proxmox-iso" "archlinux" {
 
    proxmox_url                 = "${var.proxmox_api_url}"
    username                    = "${var.proxmox_api_token_id}"
    token                       = "${var.proxmox_api_token_secret}"
    insecure_skip_tls_verify    = true

    node                        = "${var.proxmox_node}"
    vm_name                     = "arch-${formatdate("YYYYMMDD", timestamp())}"
    vm_id                       = "${var.machine_id}" 
    template_description        = "Arch Linux"

    boot_iso {
        iso_file                = "${var.arch_iso}"
        iso_storage_pool        = "${var.iso_storage_pool}"
        unmount                 = true
        iso_checksum            = "none"
    }
    
    template_name               = "kubernetes-${formatdate("YYYYMMDD", timestamp())}"

    qemu_agent                  = true

    scsi_controller             = "virtio-scsi-single"

    disks {
        disk_size               = "${var.vm_disk_size}"
        format                  = "${var.vm_disk_format}"
        storage_pool            = "${var.vm_storage_pool}"
        type                    = "scsi"
    }

    cores                       = "${var.vm_cores}"
    memory                      = "${var.vm_memory}" 
    cpu_type                    = "${var.cpu_type}"

    network_adapters {
        model                   = "virtio"
        bridge                  = "vmbr0"
        firewall                = "false"
    } 

    cloud_init                  = true
    cloud_init_storage_pool     = "${var.vm_storage_pool}"
    
    boot_command = [
        "<enter><wait10><wait10><wait10><wait10><wait10><wait10>",
        "curl -O http://{{ .HTTPIP }}:{{ .HTTPPort }}/install.sh && ",
        "chmod +x install.sh && ",
        "./install.sh<enter>"
    ]
    boot                    = "c"
    boot_wait               = "5s"

    # Use templatefile function to process the user-data template with variables
    http_content = {
        "/meta-data" = file("http/meta-data")
        "/install.sh" = file("http/install.sh")
        "/user_credentials.json" = templatefile("http/user_credentials.pkrtpl.hcl", {
            root_password       = var.root_password
            ssh_public_key      = var.ssh_public_key
            timezone            = var.timezone
            packer_username     = "packer"
        })
        "/user_configuration.json" = templatefile("http/user_configuration.pkrtpl.hcl", {})
    }

    ssh_username            = "root"
    ssh_password            = "archpassword"
    ssh_timeout             = "20m"
}

build {

    name = "archlinux"
    sources = ["proxmox-iso.archlinux"]

    provisioner "shell" {
        inline = [
            "while [ ! -f /var/lib/cloud/instance/boot-finished ]; do echo 'Waiting for cloud-init...'; sleep 10; done" 
        ]
    }
}
