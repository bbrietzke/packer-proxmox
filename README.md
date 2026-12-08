# packer-proxmox

Packer templates for building VM templates on Proxmox VE.

## Templates

| Make target   | Directory          | Description                              |
|---------------|--------------------|------------------------------------------|
| `ubuntu2604`  | `ubuntu2604/`      | Ubuntu 26.04 (Resolute Raccoon)          |
| `ubuntu2404`  | `ubuntu2404/`      | Ubuntu 24.04 (Noble Numbat)              |
| `kube`        | `ubuntu_kube/`     | Ubuntu with Kubernetes 1.37 + containerd |
| `openclaw`    | `ubuntu_openclaw/` | Ubuntu with OpenClaw                     |
| `alma10`      | `almalinux10/`     | AlmaLinux 10                             |
| `rocky10`     | `rocky10/`         | Rocky Linux 10                           |
| `centos10`    | `centos10/`        | CentOS Stream 10                         |
| `arch`        | `archlinux/`       | Arch Linux                               |
| `windows2025` | `windows2025/`     | Windows Server 2025 (sysprepped)         |

Templates are named `<name>-YYYYMMDD` and have cloud-init (Linux) or Cloudbase-Init (Windows) enabled.

## Requirements

- [Packer](https://developer.hashicorp.com/packer)
- A Proxmox VE API token
- Installer ISOs uploaded to Proxmox storage (plus the VirtIO driver ISO for Windows)

## Usage

1. Copy the example variables file and fill in your values:

   ```sh
   cp variables.example.pkvars.hcl variables.pkvars.hcl
   ```

   `variables.pkvars.hcl` holds secrets and is gitignored.

2. Build a template:

   ```sh
   make ubuntu2604
   ```

   Or build everything with `make all`.

Each target runs `packer init` and `packer build` with a fixed temporary VM ID (see the `Makefile`).
