# Отключить P2P-оптимизацию доставки обновлений (только HTTP, без раздачи другим ПК)
# Disable P2P Delivery Optimization for Windows Updates (HTTP only, no peer sharing)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо в GUI, ветка Policies НЕ используется):
#   RU (Win 10): Параметры (Win+I) -> Обновление и безопасность -> Оптимизация доставки
#                -> «Разрешить загрузки с других компьютеров» -> Откл.
#   RU (Win 11): Параметры (Win+I) -> Центр обновления Windows -> Дополнительные параметры
#                -> Оптимизация доставки -> «Разрешить загрузки с других компьютеров» -> Откл.
#   EN (Win 10): Settings (Win+I) -> Update & Security -> Delivery Optimization
#                -> "Allow downloads from other PCs" -> Off
#   EN (Win 11): Settings (Win+I) -> Windows Update -> Advanced options
#                -> Delivery Optimization -> "Allow downloads from other PCs" -> Off
#
# Что изменено / What changed:
#   До / Before:    DownloadMode = 1 (LAN) или 3 (LAN+Internet P2P)
#   После / After:  DownloadMode = 0 (только HTTP / HTTP only) в хранилище GUI (S-1-5-20) и Config.
#   Служба DoSvc НЕ отключается (это сломает Windows Update).

# На всякий случай снимаем блокирующую Policy, если была задана ранее, чтобы GUI был активен
$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
if (Test-Path $policyPath) {
    Remove-ItemProperty -Path $policyPath -Name "DODownloadMode" -ErrorAction SilentlyContinue
}

# Основное хранилище GUI-переключателя (профиль службы NetworkService, S-1-5-20)
$doSettings = "Registry::HKEY_USERS\S-1-5-20\Software\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Settings"
try {
    if (-not (Test-Path $doSettings)) { New-Item -Path $doSettings -Force | Out-Null }
    Set-ItemProperty -Path $doSettings -Name "DownloadMode"             -Type DWord -Value 0 -ErrorAction Stop
    Set-ItemProperty -Path $doSettings -Name "DownloadMode_ProviderSet" -Type DWord -Value 1 -ErrorAction Stop
} catch {
    Write-Warning "Could not write S-1-5-20 DeliveryOptimization\Settings: $_"
}

# Резервная/конфигурационная ветка HKLM (без Policies — не блокирует GUI)
$configPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
if (-not (Test-Path $configPath)) { New-Item -Path $configPath -Force | Out-Null }
Set-ItemProperty -Path $configPath -Name "DODownloadMode" -Type DWord -Value 0

Write-Host "Delivery Optimization disabled (Level 1 GUI, DownloadMode=0, toggle remains editable)."
