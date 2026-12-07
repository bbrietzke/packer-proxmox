# Variable Definitions
variable "proxmox_api_url" {
    type = string
}

variable "proxmox_api_token_id" {
    type = string
}

variable "proxmox_api_token_secret" {
    type = string
    sensitive = true
}

variable "proxmox_node" {
    type = string
}

variable "windows_admin_password" {
    type = string
    sensitive = true
    description = "Password for the built-in Administrator account"
}

variable "vm_cores" {
    type = string
    description = "Number of CPU cores for the VM"
}

variable "vm_memory" {
    type = string
    description = "Amount of memory for the VM in MB"
}

variable "vm_storage_pool" {
    type = string
    description = "Storage pool for VM disk"
}

variable "vm_disk_format" {
    type = string
    description = "Disk format (raw, qcow2, etc.)"
}

variable "cpu_type" {
    type = string
    description = "Type of CPU"
}

variable "iso_storage_pool" {
    type = string
    description = "Storage for ISO files (e.g. local:iso); the generated answer-file ISO is uploaded here"
}

variable "machine_id" {
    type = string
    description = "The VM_ID to create"
}

# Windows specific

variable "windows2025_iso" {
    type = string
    description = "Path to the Windows Server 2025 install ISO"
}

variable "virtio_iso" {
    type = string
    description = "Path to the virtio-win drivers ISO (0.1.266 or newer, for 2k25 drivers)"
}

variable "windows_disk_size" {
    type = string
    default = "64G"
    description = "Disk size for the Windows VM"
}

variable "windows_image_name" {
    type = string
    default = "Windows Server 2025 SERVERSTANDARD"
    description = "WIM image to install. SERVERSTANDARD = Desktop Experience, SERVERSTANDARDCORE = Core; DATACENTER variants also available"
}

variable "windows_product_key" {
    type = string
    default = ""
    description = "Product key; leave empty for evaluation media. Use a KMS client (GVLK) key for volume-licensed media"
}

variable "windows_timezone" {
    type = string
    default = "Central Standard Time"
    description = "Windows timezone name (tzutil /l)"
}
