# Разрешить блокировку компьютера (Win+L) — вернуть политику в состояние «Не задано»
# Re-enable workstation lock (Win+L) — reset policy to "Not Configured" in gpedit.msc
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Конфигурация пользователя -> Система -> Параметры Ctrl+Alt+Del -> «Запретить блокировку компьютера» -> Не задано
#   EN: User Configuration -> System -> Ctrl+Alt+Del Options -> "Remove Lock Computer" -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key = "Software\Microsoft\Windows\CurrentVersion\Policies\System"

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope User -Key $key -Name "DisableLockWorkstation"
    Write-Host "Workstation lock policy reset to Not Configured in gpedit.msc."
} else {
    Remove-ItemProperty -Path "HKCU:\$key" -Name "DisableLockWorkstation" -ErrorAction SilentlyContinue
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
