# Отключить сетевое обнаружение и общий доступ
# УРОВЕНЬ 1 - GUI: Параметры -> Сеть -> Дополнительные параметры общего доступа

$services = @('FDResPub','SSDPSRV','upnphost','fdPHost','LanmanServer')
foreach ($svcName in $services) {
    $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
    if ($svc) {
        Stop-Service  -Name $svcName -Force              -ErrorAction SilentlyContinue
        Set-Service   -Name $svcName -StartupType Manual -ErrorAction SilentlyContinue
        Write-Host "Service stopped: $svcName"
    }
}
try {
    Set-NetFirewallRule -DisplayGroup "Network Discovery"        -Enabled False -Profile Any -ErrorAction Stop
    Set-NetFirewallRule -DisplayGroup "File and Printer Sharing" -Enabled False -Profile Any -ErrorAction Stop
    Write-Host "Firewall rules disabled."
} catch {
    netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=no 2>&1
    netsh advfirewall firewall set rule group="Network Discovery"        new enable=no 2>&1
    Write-Host "Firewall rules disabled via netsh."
}
Write-Host "Network discovery and sharing disabled."
