# Восстановить P2P-оптимизацию доставки обновлений (режим локальной сети LAN)
# Restore Delivery Optimization (LAN peering mode)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Параметры (Win+I) -> Центр обновления Windows -> Оптимизация доставки -> Вкл. (Локальная сеть)
#   EN: Settings (Win+I) -> Windows Update -> Delivery Optimization -> On (Devices on my local network)

$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
if (Test-Path $policyPath) {
    Remove-ItemProperty -Path $policyPath -Name "DODownloadMode" -ErrorAction SilentlyContinue
}

$doSettings = "Registry::HKEY_USERS\S-1-5-20\Software\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Settings"
try {
    if (-not (Test-Path $doSettings)) { New-Item -Path $doSettings -Force | Out-Null }
    Set-ItemProperty -Path $doSettings -Name "DownloadMode"             -Type DWord -Value 1 -ErrorAction Stop
    Set-ItemProperty -Path $doSettings -Name "DownloadMode_ProviderSet" -Type DWord -Value 1 -ErrorAction Stop
} catch {
    Write-Warning "Could not update S-1-5-20 DeliveryOptimization\Settings: $_"
}

$configPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
if (-not (Test-Path $configPath)) { New-Item -Path $configPath -Force | Out-Null }
Set-ItemProperty -Path $configPath -Name "DODownloadMode" -Type DWord -Value 1

Write-Host "Delivery Optimization restored (DownloadMode=1, LAN)."
