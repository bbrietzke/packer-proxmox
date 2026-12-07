@echo off
rem Runs on each clone after sysprep: undo the build-time WinRM settings
call winrm set winrm/config/service @{AllowUnencrypted="false"}
call winrm set winrm/config/service/auth @{Basic="false"}
netsh advfirewall firewall delete rule name="WinRM HTTP (Packer)"
