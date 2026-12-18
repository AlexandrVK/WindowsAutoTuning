# Отключить сетевое обнаружение и общий доступ к файлам и принтерам
# Disable Network Discovery and File and Printer Sharing
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Центр управления сетями -> Дополнительные параметры общего доступа -> Отключить
#   EN: Network and Sharing Center -> Advanced sharing settings -> Turn off

$services = @('FDResPub','SSDPSRV','upnphost','fdPHost')
foreach ($svcName in $services) {
    $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
    if ($svc) {
        Stop-Service  -Name $svcName -Force              -ErrorAction SilentlyContinue
        Set-Service   -Name $svcName -StartupType Manual -ErrorAction SilentlyContinue
        Write-Host "Service stopped: $svcName"
    }
}

$groups = @('@FirewallAPI.dll,-28502', '@FirewallAPI.dll,-32752')
foreach ($grp in $groups) {
    try {
        Disable-NetFirewallRule -Group $grp -ErrorAction Stop
        Write-Host "Firewall group disabled: $grp"
    } catch {
        Write-Warning "Disable-NetFirewallRule failed for $grp : $_"
    }
}

Write-Host "Network discovery and file/printer sharing disabled."
