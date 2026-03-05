# Заблокировать предложение обновления до Windows 11
# Применяется только на Windows 10 — на Windows 11 пропускается автоматически
#
# УРОВЕНЬ 3 - реестр (прямая запись, gpedit эту ветку не показывает):
#   HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate
#   ProductVersion           = "Windows 10"
#   TargetReleaseVersion     = dword:1
#   TargetReleaseVersionInfo = "22H2"
#
# Проверить что сработало:
#   regedit -> HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate
#   Должны быть три перечисленных выше значения.
#
# Обновления безопасности и качества продолжают работать в штатном режиме.
# Удалить настройку: запустить Undo-версию скрипта.

$major = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentMajorVersionNumber
$build = [System.Environment]::OSVersion.Version.Build

if ($major -ge 11 -or $build -ge 22000) {
    Write-Host "Windows 11 detected (major=$major, build=$build) - skipping."
    exit 0
}

Write-Host "Windows 10 detected. Blocking Windows 11 upgrade offer..."

$key = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
If (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }

Set-ItemProperty -Path $key -Name "ProductVersion"           -Type String -Value "Windows 10"
Set-ItemProperty -Path $key -Name "TargetReleaseVersion"     -Type DWord  -Value 1
Set-ItemProperty -Path $key -Name "TargetReleaseVersionInfo" -Type String -Value "22H2"

Write-Host "Done. Verify: regedit -> HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
