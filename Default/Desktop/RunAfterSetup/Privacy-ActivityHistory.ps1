# Отключить отслеживание активности (Журнал действий / Activity History / Timeline)
# Disable Activity History / Timeline tracking and cloud upload
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в Machine\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#       -> Система -> Политики ОС:
#       - «Включить веб-канал действий»                          -> Отключено
#       - «Разрешить публикацию действий пользователей»          -> Отключено
#       - «Разрешить отправку действий пользователей»            -> Отключено
#   EN: Win+R -> gpedit.msc -> Computer Configuration -> Administrative Templates
#       -> System -> OS Policies:
#       - "Enables Activity Feed"                                -> Disabled
#       - "Allow publishing of User Activities"                  -> Disabled
#       - "Allow upload of User Activities"                      -> Disabled
#
# Что изменено / What changed:
#   До / Before:    Все 3 политики = Не задано (Not Configured)
#   После / After:  EnableActivityFeed=0, PublishUserActivities=0, UploadUserActivities=0

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key   = "SOFTWARE\Policies\Microsoft\Windows\System"
$names = @("EnableActivityFeed", "PublishUserActivities", "UploadUserActivities")

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    foreach ($n in $names) {
        Set-LocalGpoValue -Scope Machine -Key $key -Name $n -Type DWord -Value 0
    }
    Write-Host "Activity History disabled via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKLM:\$key")) { New-Item -Path "HKLM:\$key" -Force | Out-Null }
    foreach ($n in $names) { Set-ItemProperty -Path "HKLM:\$key" -Name $n -Type DWord -Value 0 }
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
