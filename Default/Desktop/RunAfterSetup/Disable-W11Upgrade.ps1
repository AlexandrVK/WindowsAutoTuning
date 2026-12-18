# Заблокировать предложение обновления до Windows 11 (только Windows 10)
# Block Windows 11 upgrade offer by pinning target Windows 10 release (Windows 10 only)
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в Machine\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#       -> Компоненты Windows -> Центр обновления Windows
#       -> Управление обновлениями, предлагаемыми из Центра обновления Windows
#       -> «Выбор целевой версии обновления компонентов» -> Включено:
#          Продукт: "Windows 10", Целевая версия: "22H2" (или текущая DisplayVersion на LTSC)
#   EN: Win+R -> gpedit.msc -> Computer Configuration -> Administrative Templates
#       -> Windows Components -> Windows Update
#       -> Manage updates offered from Windows Update
#       -> "Select the target Feature Update version" -> Enabled:
#          Product: "Windows 10", Target version: "22H2" (or current DisplayVersion on LTSC)
#
# Что изменено / What changed:
#   До / Before:    Не задано (Windows Update может предлагать Windows 11)
#   После / After:  ProductVersion="Windows 10", TargetReleaseVersion=1, TargetReleaseVersionInfo="22H2"
#   На Windows 11 (сборка >= 22000) скрипт пропускается автоматически.

$build = [System.Environment]::OSVersion.Version.Build
if ($build -ge 22000) {
    Write-Host "Windows 11 detected (build=$build) - skipping."
    exit 0
}

$cv = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion"
$edition = "$($cv.EditionID)"
$targetRelease = if ($edition -match 'EnterpriseS|LTSC|LTSB' -and $cv.DisplayVersion) {
    "$($cv.DisplayVersion)"
} else {
    "22H2"
}

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$key = "SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
Write-Host "Windows 10 detected (build=$build, edition=$edition). Pinning target release to $targetRelease..."

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope Machine -Key $key -Name "ProductVersion"           -Type String -Value "Windows 10"
    Set-LocalGpoValue -Scope Machine -Key $key -Name "TargetReleaseVersion"     -Type DWord  -Value 1
    Set-LocalGpoValue -Scope Machine -Key $key -Name "TargetReleaseVersionInfo" -Type String -Value $targetRelease
    Write-Host "Windows 11 upgrade blocked via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKLM:\$key")) { New-Item -Path "HKLM:\$key" -Force | Out-Null }
    Set-ItemProperty -Path "HKLM:\$key" -Name "ProductVersion"           -Type String -Value "Windows 10"
    Set-ItemProperty -Path "HKLM:\$key" -Name "TargetReleaseVersion"     -Type DWord  -Value 1
    Set-ItemProperty -Path "HKLM:\$key" -Name "TargetReleaseVersionInfo" -Type String -Value $targetRelease
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
