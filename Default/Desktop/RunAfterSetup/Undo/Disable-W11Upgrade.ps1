# Снять блокировку обновления до Windows 11 (вернуть политику в состояние «Не задано»)
# Remove Windows 11 upgrade block (reset policy to "Not Configured" in gpedit.msc)
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Центр обновления Windows -> «Выбор целевой версии обновления компонентов» -> Не задано
#   EN: Windows Update -> "Select the target Feature Update version" -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key   = "SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
$names = @("ProductVersion", "TargetReleaseVersion", "TargetReleaseVersionInfo")

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    foreach ($n in $names) { Remove-LocalGpoValue -Scope Machine -Key $key -Name $n }
    Write-Host "Windows 11 upgrade policy reset to Not Configured in gpedit.msc."
} else {
    foreach ($n in $names) { Remove-ItemProperty -Path "HKLM:\$key" -Name $n -ErrorAction SilentlyContinue }
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
