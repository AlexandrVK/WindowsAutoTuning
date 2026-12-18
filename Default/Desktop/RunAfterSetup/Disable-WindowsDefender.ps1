# Отключить защиту Windows Defender и подавить все предупреждения/уведомления (без блокировки ползунков защиты)
# Disable Windows Defender protection and suppress all Windows Security warnings/notifications (toggles stay editable)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (переключатели защиты — полностью обратимы в GUI, политики на движок Defender НЕ задаются):
#   RU: 1) Безопасность Windows -> Защита от вирусов и угроз -> Параметры защиты от вирусов и других угроз
#          -> «Управление настройками» -> отключить переключатели (Защита в реальном времени, Облачная защита,
#          Автоматическая отправка образцов и т.д.)
#       2) Параметры (Win+I) -> Система -> Уведомления (и действия) -> «Безопасность Windows» и
#          «Безопасность и обслуживание» -> Откл.
#   EN: 1) Windows Security -> Virus & threat protection -> Virus & threat protection settings
#          -> "Manage settings" -> turn toggles Off (Real-time protection, Cloud-delivered protection,
#          Automatic sample submission, etc.)
#       2) Settings (Win+I) -> System -> Notifications (& actions) -> "Windows Security" and
#          "Security and Maintenance" -> Off
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, Machine\Registry.pol — только для уведомлений):
#   (На Windows 10/11 SecHealthUI читает DisableNotifications ТОЛЬКО из Policies; ползунки защиты при этом остаются открытыми!)
#   RU: Win+R -> gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#       -> Компоненты Windows -> Безопасность Windows -> Уведомления:
#       - «Скрыть все уведомления»         -> Включено (DisableNotifications = 1)
#       - «Скрыть некритические уведомления» -> Включено (DisableEnhancedNotifications = 1)
#   EN: Win+R -> gpedit.msc -> Computer Configuration -> Administrative Templates
#       -> Windows Components -> Windows Security -> Notifications:
#       - "Hide all notifications"          -> Enabled (DisableNotifications = 1)
#       - "Hide non-critical notifications" -> Enabled (DisableEnhancedNotifications = 1)
#
# Что изменено / What changed:
#   До / Before:    Компоненты Defender и уведомления/предупреждения безопасности включены
#   После / After:  Set-MpPreference отключает компоненты защиты; уведомления и предупреждения
#                   Windows Security скрыты через gpedit.msc (DisableNotifications/DisableEnhancedNotifications=1)
#                   + HKCU тосты (SecurityAndMaintenance, Windows.Defender.SecurityCenter = 0).

if (Get-Command Set-MpPreference -ErrorAction SilentlyContinue) {
    $prefs = @(
        @{ DisableRealtimeMonitoring     = $true },
        @{ DisableBehaviorMonitoring     = $true },
        @{ DisableIOAVProtection         = $true },
        @{ MAPSReporting                 = 0 },
        @{ SubmitSamplesConsent          = 2 },
        @{ EnableNetworkProtection       = 'Disabled' },
        @{ PUAProtection                 = 'Disabled' },
        @{ EnableControlledFolderAccess  = 'Disabled' },
        @{ DisableRemovableDriveScanning = $true },
        @{ DisableArchiveScanning        = $true },
        @{ DisableScanningNetworkFiles   = $true }
    )

    foreach ($p in $prefs) {
        $name = ($p.Keys | Select-Object -First 1)
        try {
            Set-MpPreference @p -ErrorAction Stop
        } catch {
            Write-Warning "Set-MpPreference -$name skipped/blocked (Tamper Protection or service unavailable): $_"
        }
    }
    Write-Host "Windows Defender preferences updated (GUI toggles remain editable)."
} else {
    Write-Warning "Set-MpPreference cmdlet not found (Windows Defender not installed/enabled)."
}

# --- Уровень 1 (HKCU): отключить тост-уведомления в Параметрах Windows ---
$toastKeys = @(
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance",
    "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.Defender.SecurityCenter"
)
foreach ($notifKey in $toastKeys) {
    if (-not (Test-Path $notifKey)) { New-Item -Path $notifKey -Force | Out-Null }
    Set-ItemProperty -Path $notifKey -Name "Enabled" -Type DWord -Value 0
}

# Некритические отчёты движка Defender (обычная ветка HKLM)
$repKey = "HKLM:\SOFTWARE\Microsoft\Windows Defender\Reporting"
if (-not (Test-Path $repKey)) { New-Item -Path $repKey -Force | Out-Null }
Set-ItemProperty -Path $repKey -Name "DisableEnhancedNotifications" -Type DWord -Value 1 -ErrorAction SilentlyContinue

# --- Уровень 2 (gpedit.msc / Machine\Registry.pol): скрыть все предупреждения и уведомления Windows Security ---
$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$wdscPolKey = "SOFTWARE\Policies\Microsoft\Windows Defender Security Center\Notifications"
if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope Machine -Key $wdscPolKey -Name "DisableNotifications"         -Type DWord -Value 1
    Set-LocalGpoValue -Scope Machine -Key $wdscPolKey -Name "DisableEnhancedNotifications" -Type DWord -Value 1
    Write-Host "Windows Security notifications hidden via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKLM:\$wdscPolKey")) { New-Item -Path "HKLM:\$wdscPolKey" -Force | Out-Null }
    Set-ItemProperty -Path "HKLM:\$wdscPolKey" -Name "DisableNotifications"         -Type DWord -Value 1
    Set-ItemProperty -Path "HKLM:\$wdscPolKey" -Name "DisableEnhancedNotifications" -Type DWord -Value 1
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}

# Перезапустить значок трея SecurityHealthSystray (если запущен), чтобы политика уведомлений применилась сразу
$tray = Get-Process -Name "SecurityHealthSystray" -ErrorAction SilentlyContinue
if ($tray) {
    Stop-Process -Name "SecurityHealthSystray" -Force -ErrorAction SilentlyContinue
    $trayExe = Join-Path $env:SystemRoot "System32\SecurityHealthSystray.exe"
    if (Test-Path $trayExe) { Start-Process $trayExe -ErrorAction SilentlyContinue }
}

Write-Host "Windows Defender disabled and security notifications suppressed."
