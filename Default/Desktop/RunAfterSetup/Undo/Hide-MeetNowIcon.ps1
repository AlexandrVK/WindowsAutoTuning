# Показать иконку Meet Now в системном трее (вернуть политику в состояние «Не задано»)
# Restore the Meet Now icon on Windows 10 (reset policy to "Not Configured" in gpedit.msc)
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Конфигурация пользователя -> Меню «Пуск» и панель задач -> «Удалить значок "Собрание"» -> Не задано
#   EN: User Configuration -> Start Menu and Taskbar -> "Remove the Meet Now icon" -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key = "Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope User -Key $key -Name "HideSCAMeetNow"
    Write-Host "Meet Now policy reset to Not Configured in gpedit.msc."
} else {
    Remove-ItemProperty -Path "HKCU:\$key" -Name "HideSCAMeetNow" -ErrorAction SilentlyContinue
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
