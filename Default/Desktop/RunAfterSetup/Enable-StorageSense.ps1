# Включить «Контроль памяти» (автоочистка временных файлов и корзины старше 14 дней раз в 7 дней)
# Enable Storage Sense (auto-clean temp files & Recycle Bin items older than 14 days every 7 days)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Параметры (Win+I) -> Система -> Память -> «Контроль памяти» -> Вкл.
#       -> Настроить контроль памяти: Запуск = Каждую неделю; Удалять временные файлы = Вкл.;
#       Удалять файлы в корзине = Через 14 дней
#   EN: Settings (Win+I) -> System -> Storage -> "Storage Sense" -> On
#       -> Configure Storage Sense: Run Storage Sense = Every week; Delete temporary files = On;
#       Delete files in Recycle Bin = 14 days
#
# Что изменено / What changed:
#   До / Before:    StoragePolicy\"01" = 0 (отключён / Off)
#   После / After:  "01"=1 (Вкл.), "04"=1 (Временные файлы), "08"=1 (Корзина), "256"=14 (14 дней), "2048"=7 (каждые 7 дней)

$path = "HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy"
if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
Set-ItemProperty -Path $path -Name "01"   -Type DWord -Value 1
Set-ItemProperty -Path $path -Name "04"   -Type DWord -Value 1
Set-ItemProperty -Path $path -Name "08"   -Type DWord -Value 1
Set-ItemProperty -Path $path -Name "256"  -Type DWord -Value 14
Set-ItemProperty -Path $path -Name "2048" -Type DWord -Value 7
Write-Host "Storage Sense enabled (every 7 days, temp files & recycle bin older than 14 days)."
Write-Host "Configure: Settings -> System -> Storage -> Configure Storage Sense."
