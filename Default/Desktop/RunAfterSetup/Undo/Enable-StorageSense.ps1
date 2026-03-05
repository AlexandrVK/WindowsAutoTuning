# Отключить контроль памяти (Storage Sense)
# УРОВЕНЬ 1 - GUI: Параметры -> Система -> Память -> Storage Sense

$path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
If (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
Set-ItemProperty -Path $path -Name "01" -Type DWord -Value 0
Write-Host "Storage Sense disabled."
