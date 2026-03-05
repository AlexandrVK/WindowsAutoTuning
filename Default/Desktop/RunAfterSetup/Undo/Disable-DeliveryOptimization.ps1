# Восстановить оптимизацию доставки (режим LAN)
# УРОВЕНЬ 1 - GUI: Параметры -> Центр обновления Windows -> Оптимизация доставки

$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization"
Remove-ItemProperty -Path $policyPath -Name "DODownloadMode" -ErrorAction SilentlyContinue

$configPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config"
If (-not (Test-Path $configPath)) { New-Item -Path $configPath -Force | Out-Null }
Set-ItemProperty -Path $configPath -Name "DODownloadMode" -Type DWord -Value 3

$svc = Get-Service -Name "DoSvc" -ErrorAction SilentlyContinue
If ($svc) {
    Set-Service   -Name "DoSvc" -StartupType Automatic -ErrorAction SilentlyContinue
    Start-Service -Name "DoSvc"                         -ErrorAction SilentlyContinue
}
Write-Host "Delivery Optimization restored (DODownloadMode=3, LAN)."
