# Installs Cloudbase-Init (cloud-init for Windows) so clones pick up their
# hostname, Administrator password, network and SSH keys from the Proxmox
# cloud-init drive.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$msi = "$env:TEMP\CloudbaseInitSetup.msi"
$log = "C:\Windows\Temp\cloudbase-init-install.log"

Write-Output "Downloading Cloudbase-Init"
Invoke-WebRequest -UseBasicParsing -Uri "https://www.cloudbase.it/downloads/CloudbaseInitSetup_Stable_x64.msi" -OutFile $msi

Write-Output "Installing Cloudbase-Init"
$p = Start-Process msiexec.exe -Wait -PassThru -ArgumentList @(
    "/i", "`"$msi`"", "/qn", "/norestart", "/l*v", "`"$log`"",
    "RUN_SERVICE_AS_LOCAL_SYSTEM=1"
)
if ($p.ExitCode -ne 0) {
    Get-Content $log -Tail 30
    throw "Cloudbase-Init install failed with exit code $($p.ExitCode)"
}
Remove-Item -Force $msi

# The service starts after install; with no cloud-init drive attached it does
# nothing useful, so stop it until the clone's first boot.
Stop-Service cloudbase-init -ErrorAction SilentlyContinue
Write-Output "Cloudbase-Init installed"
