#cloud-config
autoinstall:
  version: 1
  locale: en_US
  keyboard:
    layout: us
  ssh:
    install-server: true
    allow-pw: true
    authorized-keys:
      - "${ssh_public_key}"
    allow_public_ssh_keys: true
  packages:
    - sudo
    - qemu-guest-agent
  apt:
    geoip: false
    fallback: offline-install
  storage:
    layout:
      name: direct
    swap:
      size: 0
  network:
    version: 2
    ethernets:
      all-en:
        match:
          name: en*
        dhcp4: false
        addresses:
          - 192.168.3.250/24
        routes:
          - to: default
            via: 192.168.3.1
        nameservers:
          addresses:
            - 1.1.1.1
            - 8.8.8.8
      all-eth:
        match:
          name: eth*
        dhcp4: true
  user-data:
    package_upgrade: true
    timezone: ${timezone}
    disable_root: false
    ssh_pwauth: true
    users:
      - name: ubuntu
        groups: [adm, sudo]
        shell: /bin/bash
        sudo: ALL=(ALL) NOPASSWD:ALL
        lock_passwd: false
        plain_text_passwd: "${root_password}"
        ssh_authorized_keys:
          - "${ssh_public_key}"
