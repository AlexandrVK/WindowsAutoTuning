# Включить сетевое обнаружение и общий доступ к файлам и принтерам
#
# УРОВЕНЬ 1 - GUI:
#   Параметры (Win+I) -> Сеть и Интернет -> Ethernet (или Wi-Fi)
#   -> Изменить дополнительные параметры общего доступа
#   Включить: Сетевое обнаружение, Общий доступ к файлам и принтерам

$services = @('FDResPub','SSDPSRV','upnphost','fdPHost','LanmanServer')
foreach ($svcName in $services) {
    $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
    if ($svc) {
        Set-Service   -Name $svcName -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name $svcName                        -ErrorAction SilentlyContinue
        Write-Host "Service started: $svcName"
    }
}

try {
    Set-NetFirewallRule -DisplayGroup "Network Discovery"           -Enabled True -Profile Any -ErrorAction Stop
    Set-NetFirewallRule -DisplayGroup "File and Printer Sharing"    -Enabled True -Profile Any -ErrorAction Stop
    Write-Host "Firewall rules enabled."
} catch {
    Write-Warning "Set-NetFirewallRule failed, trying netsh..."
    netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=yes 2>&1
    netsh advfirewall firewall set rule group="Network Discovery"        new enable=yes 2>&1
    Write-Host "Firewall rules enabled via netsh."
}
Write-Host "Network discovery and sharing enabled."
