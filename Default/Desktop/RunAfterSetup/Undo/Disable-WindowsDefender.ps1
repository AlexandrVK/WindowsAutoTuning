# Восстановить защиту Windows Defender и уведомления безопасности (сбросить политики уведомлений в «Не задано»)
# Restore Windows Defender protection and security notifications (reset notification policies to "Not Configured")
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Безопасность Windows -> Защита от вирусов и угроз -> Управление настройками -> Вкл.;
#       Параметры -> Система -> Уведомления -> Безопасность Windows -> Вкл.
#   EN: Windows Security -> Virus & threat protection -> Manage settings -> On;
#       Settings -> System -> Notifications -> Windows Security -> On
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Конфигурация компьютера -> Компоненты Windows -> Безопасность Windows -> Уведомления -> Не задано
#   EN: Computer Configuration -> Windows Components -> Windows Security -> Notifications -> Not Configured

if (Get-Command Set-MpPreference -ErrorAction SilentlyContinue) {
    $prefs = @(
        @{ DisableRealtimeMonitoring     = $false },
        @{ DisableBehaviorMonitoring     = $false },
        @{ DisableIOAVProtection         = $false },
        @{ MAPSReporting                 = 2 },
        @{ SubmitSamplesConsent          = 1 },
        @{ EnableNetworkProtection       = 'Disabled' },
        @{ PUAProtection                 = 'Enabled' },
        @{ EnableControlledFolderAccess  = 'Disabled' },
        @{ DisableRemovableDriveScanning = $false },
        @{ DisableArchiveScanning        = $false },
        @{ DisableScanningNetworkFiles   = $false }
    )

    foreach ($p in $prefs) {
        $name = ($p.Keys | Select-Object -First 1)
        try {
            Set-MpPreference @p -ErrorAction Stop
        } catch {
            Write-Warning "Set-MpPreference -$name failed: $_"
        }
    }
    Write-Host "Windows Defender preferences restored."
} else {
    Write-Warning "Set-MpPreference cmdlet not found."
}

# Восстановить тост-уведомления (HKCU)
$toastKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.Defender.SecurityCenter"
)
foreach ($notifKey in $toastKeys) {
    if (-not (Test-Path $notifKey)) { New-Item -Path $notifKey -Force | Out-Null }
    Set-ItemProperty -Path $notifKey -Name "Enabled" -Type DWord -Value 1
}

# Восстановить отчёты Defender (HKLM)
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Defender\Reporting" `
    -Name "DisableEnhancedNotifications" -ErrorAction SilentlyContinue

# Сбросить политики уведомлений в gpedit.msc -> «Не задано»
$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$wdscPolKey = "SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications"
if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope Machine -Key $wdscPolKey -Name "DisableNotifications"
    Remove-LocalGpoValue -Scope Machine -Key $wdscPolKey -Name "DisableEnhancedNotifications"
    Write-Host "Windows Security notification policies reset to Not Configured in gpedit.msc."
} else {
    Remove-ItemProperty -Path "HKLM:\$wdscPolKey" -Name "DisableNotifications"         -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\$wdscPolKey" -Name "DisableEnhancedNotifications" -ErrorAction SilentlyContinue
}

# Удалить возможную старую не-Policy ветку
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Defender Security Center\Notifications" -Name "DisableNotifications"         -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows Defender Security Center\Notifications" -Name "DisableEnhancedNotifications" -ErrorAction SilentlyContinue

Write-Host "Windows Defender and notifications restored."
