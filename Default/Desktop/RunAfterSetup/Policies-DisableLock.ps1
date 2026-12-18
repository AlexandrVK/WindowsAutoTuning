# Запретить блокировку рабочей станции (Win+L и Ctrl+Alt+Del -> Блокировать)
# Disable workstation lock (Win+L and Ctrl+Alt+Del -> Lock)
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в User\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация пользователя -> Административные шаблоны
#       -> Система -> Параметры Ctrl+Alt+Del
#       -> «Запретить блокировку компьютера» -> Включено
#   EN: Win+R -> gpedit.msc -> User Configuration -> Administrative Templates
#       -> System -> Ctrl+Alt+Del Options
#       -> "Remove Lock Computer" -> Enabled
#
# Что изменено / What changed:
#   До / Before:    Не задано (блокировка разрешена / lock allowed)
#   После / After:  DisableLockWorkstation = 1 (блокировка отключена / lock disabled)

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key = "Software\Microsoft\Windows\CurrentVersion\Policies\System"

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope User -Key $key -Name "DisableLockWorkstation" -Type DWord -Value 1
    Write-Host "Workstation lock disabled via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKCU:\$key")) { New-Item -Path "HKCU:\$key" -Force | Out-Null }
    Set-ItemProperty -Path "HKCU:\$key" -Name "DisableLockWorkstation" -Type DWord -Value 1
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
