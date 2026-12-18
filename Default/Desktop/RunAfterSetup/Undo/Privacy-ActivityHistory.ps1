# Восстановить журнал активности (вернуть политики в состояние «Не задано»)
# Restore Activity History (reset policies to "Not Configured" in gpedit.msc)
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Конфигурация компьютера -> Система -> Политики ОС -> Не задано
#   EN: Computer Configuration -> System -> OS Policies -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key   = "SOFTWARE\Policies\Microsoft\Windows\System"
$names = @("EnableActivityFeed", "PublishUserActivities", "UploadUserActivities")

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    foreach ($n in $names) { Remove-LocalGpoValue -Scope Machine -Key $key -Name $n }
    Write-Host "Activity History policies reset to Not Configured in gpedit.msc."
} else {
    foreach ($n in $names) { Remove-ItemProperty -Path "HKLM:\$key" -Name $n -ErrorAction SilentlyContinue }
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
