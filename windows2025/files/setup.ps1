# Runs once at first logon (from autounattend.xml FirstLogonCommands).
# Installs the virtio drivers + QEMU guest agent so Packer can find the VM's IP,
# then opens WinRM so Packer can connect.
$ErrorActionPreference = "Stop"
Start-Transcript -Path "C:\Windows\Temp\packer-setup.log"

# Treat every network as Private so WinRM's firewall rule applies
Get-NetConnectionProfile | Set-NetConnectionProfile -NetworkCategory Private

# virtio-win guest tools (all drivers, balloon service, qemu-ga)
$virtio = Get-PSDrive -PSProvider FileSystem |
    Where-Object { Test-Path (Join-Path $_.Root "virtio-win-guest-tools.exe") } |
    Select-Object -First 1
if ($virtio) {
    $installer = Join-Path $virtio.Root "virtio-win-guest-tools.exe"
    Write-Output "Installing $installer"
    Start-Process -FilePath $installer -ArgumentList "/install", "/quiet", "/norestart" -Wait
} else {
    Write-Warning "virtio-win ISO not found; QEMU guest agent not installed"
}

# WinRM for Packer (HTTP + basic auth; locked down again before sysprep)
Enable-PSRemoting -Force -SkipNetworkProfileCheck
winrm set winrm/config/service '@{AllowUnencrypted="true"}'
winrm set winrm/config/service/auth '@{Basic="true"}'
winrm set winrm/config/winrs '@{MaxMemoryPerShellMB="2048"}'
New-NetFirewallRule -DisplayName "WinRM HTTP (Packer)" -Direction Inbound -Protocol TCP -LocalPort 5985 -Action Allow -Profile Any
Set-Service -Name WinRM -StartupType Automatic
Restart-Service WinRM

Stop-Transcript
