{
    "bootloader": "systemd-bootctl",
    "disk_layouts": {
        "/dev/vda": {
            "partitions": [
                {"boot": true, "size": "512MiB", "type": "primary", "filesystem": "fat32", "mountpoint": "/boot"},
                {"size": "100%", "type": "primary", "filesystem": "ext4", "mountpoint": "/"}
            ]
        }
    },
    "hostname": "arch-template",
    "kernels": ["linux"],
    "locale": {
        "keyboard-layout": "us",
        "locale": "en_US.UTF-8"
    },
    "network_config": {
        "type": "NetworkManager"
    },
    "profile": {
        "main": "minimal"
    },
    "additional-packages": ["qemu-guest-agent", "cloud-init", "openssh", "sudo"]
}
