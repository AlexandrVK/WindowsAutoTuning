# Скрыть иконку «Позвонить / Собрание» (Meet Now) в системном трее (только Windows 10)
# Hide the "Meet Now" icon from the taskbar notification area (Windows 10 only)
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в User\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация пользователя -> Административные шаблоны
#       -> Меню «Пуск» и панель задач -> «Удалить значок "Собрание"» -> Включено
#   EN: Win+R -> gpedit.msc -> User Configuration -> Administrative Templates
#       -> Start Menu and Taskbar -> "Remove the Meet Now icon" -> Enabled
#
# Что изменено / What changed:
#   До / Before:    Не задано (значок Meet Now показан на Win 10)
#   После / After:  HideSCAMeetNow = 1 (скрыто; на Windows 11 пропускается автоматически)

$build = [System.Environment]::OSVersion.Version.Build
if ($build -ge 22000) {
    Write-Host "Windows 11 detected (build=$build) - Meet Now does not exist, skipping."
    exit 0
}

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key = "Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope User -Key $key -Name "HideSCAMeetNow" -Type DWord -Value 1
    Write-Host "Meet Now icon hidden via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKCU:\$key")) { New-Item -Path "HKCU:\$key" -Force | Out-Null }
    Set-ItemProperty -Path "HKCU:\$key" -Name "HideSCAMeetNow" -Type DWord -Value 1
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
