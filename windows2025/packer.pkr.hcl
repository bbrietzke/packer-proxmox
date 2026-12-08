packer {
  required_plugins {
    name = {
      version = "~> 1.2.3"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

locals {
    build_date      = formatdate("YYYYMMDD", timestamp())
    # Escape the password for use inside the XML answer files
    xml_password    = replace(replace(replace(var.windows_admin_password, "&", "&amp;"), "<", "&lt;"), ">", "&gt;")
    # iso_storage_pool is "storage:iso"; uploads need just the storage name
    upload_storage  = split(":", var.iso_storage_pool)[0]
}

source "proxmox-iso" "windows2025" {

    proxmox_url                 = "${var.proxmox_api_url}"
    username                    = "${var.proxmox_api_token_id}"
    token                       = "${var.proxmox_api_token_secret}"
    insecure_skip_tls_verify    = true

    node                        = "${var.proxmox_node}"
    vm_name                     = "windows2025-${local.build_date}"
    vm_id                       = "${var.machine_id}"
    template_name               = "windows2025-${local.build_date}"
    template_description        = "Windows Server 2025 (sysprepped)"

    # UEFI + Secure Boot + TPM 2.0
    os                          = "win11"
    machine                     = "q35"
    bios                        = "ovmf"

    efi_config {
        efi_storage_pool        = "${var.vm_storage_pool}"
        efi_type                = "4m"
        pre_enrolled_keys       = true
    }

    tpm_config {
        tpm_storage_pool        = "${var.vm_storage_pool}"
        tpm_version             = "v2.0"
    }

    # Windows install media
    boot_iso {
        type                    = "sata"
        index                   = 0
        iso_file                = "${var.windows2025_iso}"
        unmount                 = true
        iso_checksum            = "none"
    }

    # virtio drivers + guest tools
    additional_iso_files {
        type                    = "sata"
        index                   = 1
        iso_file                = "${var.virtio_iso}"
        unmount                 = true
        iso_checksum            = "none"
    }

    # Answer file + first logon script, built locally and uploaded
    additional_iso_files {
        type                    = "sata"
        index                   = 2
        iso_storage_pool        = local.upload_storage
        unmount                 = true
        cd_label                = "UNATTEND"
        cd_content = {
            "autounattend.xml" = templatefile("files/autounattend.xml.pkrtpl.hcl", {
                admin_password  = local.xml_password
                image_name      = var.windows_image_name
                product_key     = var.windows_product_key
                timezone        = var.windows_timezone
            })
            "setup.ps1" = file("files/setup.ps1")
        }
    }

    qemu_agent                  = true

    scsi_controller             = "virtio-scsi-single"

    disks {
        disk_size               = "${var.windows_disk_size}"
        format                  = "${var.vm_disk_format}"
        storage_pool            = "${var.vm_storage_pool}"
        type                    = "scsi"
        discard                 = true
        io_thread               = true
    }

    cores                       = "${var.vm_cores}"
    memory                      = "${var.vm_memory}"
    cpu_type                    = "${var.cpu_type}"

    network_adapters {
        model                   = "virtio"
        bridge                  = "vmbr0"
        firewall                = "false"
    }

    # Cloud-init drive for Cloudbase-Init; ostype win11 makes Proxmox use configdrive2
    cloud_init                  = true
    cloud_init_storage_pool     = "${var.vm_storage_pool}"

    # Empty disk falls through to the DVD on first boot; installed OS boots after
    boot                        = "order=scsi0;sata0"
    boot_wait                   = "3s"
    # Answer "Press any key to boot from CD or DVD"
    boot_command                = ["<enter><wait1><enter><wait1><enter><wait1><enter><wait1><enter>"]

    communicator                = "winrm"
    winrm_username              = "Administrator"
    winrm_password              = "${var.windows_admin_password}"
    winrm_timeout               = "2h"
    winrm_use_ssl               = false
    winrm_insecure              = true
}

build {

    name = "windows-server-2025"
    sources = ["proxmox-iso.windows2025"]

    provisioner "powershell" {
        script = "windows2025/files/install-cloudbase-init.ps1"
    }

    provisioner "file" {
        source      = "windows2025/files/cloudbase-init.conf"
        destination = "C:\\Program Files\\Cloudbase Solutions\\Cloudbase-Init\\conf\\cloudbase-init.conf"
    }

    provisioner "file" {
        source      = "windows2025/files/cloudbase-init-unattend.conf"
        destination = "C:\\Program Files\\Cloudbase Solutions\\Cloudbase-Init\\conf\\cloudbase-init-unattend.conf"
    }

    # Answer file used by clones on first boot after sysprep
    provisioner "file" {
        content = templatefile("files/sysprep-unattend.xml.pkrtpl.hcl", {
            admin_password  = local.xml_password
            timezone        = var.windows_timezone
        })
        destination = "C:\\Windows\\System32\\Sysprep\\unattend.xml"
    }

    provisioner "powershell" {
        inline = ["New-Item -ItemType Directory -Force -Path C:\\Windows\\Setup\\Scripts | Out-Null"]
    }

    # On clones, turn off the insecure WinRM settings Packer needed
    provisioner "file" {
        source      = "windows2025/files/SetupComplete.cmd"
        destination = "C:\\Windows\\Setup\\Scripts\\SetupComplete.cmd"
    }

    provisioner "powershell" {
        inline = [
            "Remove-Item -Force -ErrorAction SilentlyContinue C:\\Windows\\Temp\\*",
            # Forget any Cloudbase-Init runs during the build so clones start fresh
            "Get-ChildItem 'HKLM:\\SOFTWARE\\Cloudbase Solutions\\Cloudbase-Init' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force",
            "Remove-Item -Force -ErrorAction SilentlyContinue 'C:\\Program Files\\Cloudbase Solutions\\Cloudbase-Init\\log\\*'",
            "$tag = \"$env:SystemRoot\\System32\\Sysprep\\Sysprep_succeeded.tag\"",
            "Remove-Item -Force -ErrorAction SilentlyContinue $tag",
            "& $env:SystemRoot\\System32\\Sysprep\\sysprep.exe /generalize /oobe /mode:vm /quit /unattend:C:\\Windows\\System32\\Sysprep\\unattend.xml | Out-Null",
            # Sysprep writes this tag on success (GeneralizationState ends at 4, not 7, on Server 2025)
            "$deadline = (Get-Date).AddMinutes(30)",
            "while (-not (Test-Path $tag)) { if ((Get-Date) -gt $deadline) { Get-Content \"$env:SystemRoot\\System32\\Sysprep\\Panther\\setuperr.log\"; throw 'Sysprep did not succeed' }; Start-Sleep 5 }",
            "Write-Output 'Sysprep complete'",
        ]
    }
}
