# Снять блокировку обновления до Windows 11
# УРОВЕНЬ 2 - gpedit: Центр обновления Windows для бизнеса -> Не задано

$key = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
foreach ($name in @("ProductVersion","TargetReleaseVersion","TargetReleaseVersionInfo")) {
    Remove-ItemProperty -Path $key -Name $name -ErrorAction SilentlyContinue
    Write-Host "Removed: $name"
}
Write-Host "Windows 11 upgrade block removed."
