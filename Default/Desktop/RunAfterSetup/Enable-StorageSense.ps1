# Включить контроль памяти (Storage Sense)
#
# УРОВЕНЬ 1 - GUI:
#   Параметры (Win+I) -> Система -> Память
#   -> "Контроль памяти" -> включить переключатель
#
# StoragePolicy: "01"=вкл, "2048"=интервал запуска (дни), "08"=возраст корзины (дни)
# До изменения: "01"=0 (отключён)
# После: "01"=1, запуск каждые 7 дней, очистка корзины старше 14 дней

$path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
If (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
Set-ItemProperty -Path $path -Name "01"   -Type DWord -Value 1
Set-ItemProperty -Path $path -Name "2048" -Type DWord -Value 7
Set-ItemProperty -Path $path -Name "08"   -Type DWord -Value 14
Write-Host "Storage Sense enabled (every 7 days, recycle bin older than 14 days)."
Write-Host "Configure: Settings -> System -> Storage -> Configure Storage Sense."
