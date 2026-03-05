# Отключить P2P оптимизацию доставки обновлений
# DODownloadMode 0 = только HTTP, без раздачи другим ПК
#
# УРОВЕНЬ 1 - GUI:
#   Параметры (Win+I) -> Центр обновления Windows -> Дополнительные параметры
#   -> Оптимизация доставки -> Разрешить загрузку с других компьютеров: Откл.
#
# Пишем в обе ветки: Policy (приоритет) и Config (фактическая).
# DoSvc НЕ отключается — это сломает Windows Update.
# До изменения: DODownloadMode = 3 (LAN+Internet P2P)
# После:        DODownloadMode = 0 (только HTTP)

# Policy ветка (читается в первую очередь)
$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
If (-not (Test-Path $policyPath)) { New-Item -Path $policyPath -Force | Out-Null }
Set-ItemProperty -Path $policyPath -Name "DODownloadMode" -Type DWord -Value 0

# Config ветка (фактическая настройка)
$configPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
If (-not (Test-Path $configPath)) { New-Item -Path $configPath -Force | Out-Null }
Set-ItemProperty -Path $configPath -Name "DODownloadMode" -Type DWord -Value 0

Write-Host "Delivery Optimization disabled (DODownloadMode=0 in Policy and Config)."
