# Восстановить защиту Windows Defender
# УРОВЕНЬ 1 - GUI: Windows Security -> Virus & threat protection

Set-MpPreference -DisableRealtimeMonitoring       $false
Set-MpPreference -DisableBehaviorMonitoring       $false
Set-MpPreference -DisableIOAVProtection           $false
Set-MpPreference -MAPSReporting                   2
Set-MpPreference -SubmitSamplesConsent            1
Set-MpPreference -EnableNetworkProtection         Enabled
Set-MpPreference -PUAProtection                   Enabled
Set-MpPreference -EnableControlledFolderAccess    Disabled
Set-MpPreference -DisableRemovableDriveScanning   $false
Set-MpPreference -DisableArchiveScanning          $false
Set-MpPreference -DisableScanningNetworkFiles     $false
Write-Host "Windows Defender restored."
