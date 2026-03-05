# Отключить защиту Windows Defender
#
# УРОВЕНЬ 1 - GUI:
#   Безопасность Windows -> Защита от вирусов и угроз
#   -> Параметры защиты -> отключить все переключатели
#
# ПРИМЕЧАНИЕ: защита в реальном времени при перезагрузке включается автоматически
# если включён Tamper Protection. Для постоянного отключения сначала отключите
# Tamper Protection вручную в GUI Безопасности Windows.

Set-MpPreference -DisableRealtimeMonitoring       $true
Set-MpPreference -DisableBehaviorMonitoring       $true
Set-MpPreference -DisableIOAVProtection           $true
Set-MpPreference -MAPSReporting                   0
Set-MpPreference -SubmitSamplesConsent            2
Set-MpPreference -EnableNetworkProtection         Disabled
Set-MpPreference -PUAProtection                   Disabled
Set-MpPreference -EnableControlledFolderAccess    Disabled
Set-MpPreference -DisableRemovableDriveScanning   $true
Set-MpPreference -DisableArchiveScanning          $true
Set-MpPreference -DisableScanningNetworkFiles     $true

$notifKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance"
If (-not (Test-Path $notifKey)) { New-Item -Path $notifKey -Force | Out-Null }
Set-ItemProperty -Path $notifKey -Name "Enabled" -Type DWord -Value 0

Write-Host "Windows Defender disabled."
Write-Host "Note: real-time protection restores after reboot if Tamper Protection is on."
