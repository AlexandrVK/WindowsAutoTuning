# Отключить контроль памяти (Storage Sense)
# Disable Storage Sense
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Параметры (Win+I) -> Система -> Память -> «Контроль памяти» -> Откл.
#   EN: Settings (Win+I) -> System -> Storage -> "Storage Sense" -> Off

$path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
If (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
Set-ItemProperty -Path $path -Name "01" -Type DWord -Value 0
Write-Host "Storage Sense disabled."
