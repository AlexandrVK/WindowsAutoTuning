# Отключить виджет «Новости и интересы» (Windows 10) / «Мини-приложения (Widgets)» (Windows 11)
# Disable "News and Interests" (Windows 10) / "Widgets" taskbar button (Windows 11)
#
# Windows 11 — УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо в GUI, политика Dsh НЕ задаётся):
#   RU: Параметры (Win+I) -> Персонализация -> Панель задач -> Элементы панели задач -> «Мини-приложения» -> Откл.
#   EN: Settings (Win+I) -> Personalization -> Taskbar -> Taskbar items -> "Widgets" -> Off
#   Реестр: HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -> TaskbarDa = 0 (до: 1)
#
# Windows 10 — УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, Machine\Registry.pol):
#   (На Win 10 22H2 прямая запись в HKCU\...\Feeds сбрасывается проводником без политики.)
#   RU: Win+R -> gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#       -> Компоненты Windows -> Новости и интересы -> «Включить новости и интересы на панели задач» -> Отключено
#   EN: Win+R -> gpedit.msc -> Computer Configuration -> Administrative Templates
#       -> Windows Components -> News and interests -> "Enable news and interests on the taskbar" -> Disabled
#   До / Before:    EnableFeeds = Не задано, ShellFeedsTaskbarViewMode = 0
#   После / After:  EnableFeeds = 0 (в Registry.pol), ShellFeedsTaskbarViewMode = 2

$build = [System.Environment]::OSVersion.Version.Build

if ($build -ge 22000) {
    # --- Windows 11: чистый Уровень 1 (обратимо в Параметрах) ---
    # Снять возможную старую политику Dsh, чтобы не блокировать тумблер в GUI
    $helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
    if (Test-Path $helper) {
        . $helper
        Remove-LocalGpoValue -Scope Machine -Key "SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests"
    } else {
        Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -ErrorAction SilentlyContinue
    }

    $advPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    if (-not (Test-Path $advPath)) { New-Item -Path $advPath -Force | Out-Null }
    Set-ItemProperty -Path $advPath -Name "TaskbarDa" -Type DWord -Value 0
    Write-Host "Windows 11: Widgets hidden on taskbar (Level 1 GUI, TaskbarDa=0, editable in Settings)."
} else {
    # --- Windows 10: Уровень 2 через Registry.pol (видно в gpedit.msc) + HKCU Feeds ---
    $helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
    if (Test-Path $helper) { . $helper }

    $feedsPolKey = "SOFTWARE\Policies\Microsoft\Windows\Windows Feeds"
    if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
        Set-LocalGpoValue -Scope Machine -Key $feedsPolKey -Name "EnableFeeds" -Type DWord -Value 0
        Write-Host "Windows 10: News and Interests disabled via Local Group Policy (visible in gpedit.msc)."
    } else {
        if (-not (Test-Path "HKLM:\$feedsPolKey")) { New-Item -Path "HKLM:\$feedsPolKey" -Force | Out-Null }
        Set-ItemProperty -Path "HKLM:\$feedsPolKey" -Name "EnableFeeds" -Type DWord -Value 0
        Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
    }

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500

    $feedsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds"
    if (-not (Test-Path $feedsPath)) { New-Item -Path $feedsPath -Force | Out-Null }
    Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarViewMode"    -Type DWord -Value 2
    Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarOpenOnHover" -Type DWord -Value 0

    Start-Sleep -Milliseconds 700
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
        Start-Process explorer.exe
    }
    Write-Host "Windows 10: News and Interests disabled."
}
