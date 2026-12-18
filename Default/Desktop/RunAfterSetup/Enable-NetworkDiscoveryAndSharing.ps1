# Включить сетевое обнаружение и общий доступ к файлам и принтерам
# Enable Network Discovery and File and Printer Sharing
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Панель управления -> Центр управления сетями и общим доступом -> Изменить дополнительные параметры общего доступа
#       (или Win 11: Параметры -> Сеть и Интернет -> Дополнительные сетевые параметры -> Дополнительные параметры общего доступа)
#       -> «Включить сетевое обнаружение» и «Включить общий доступ к файлам и принтерам»
#   EN: Control Panel -> Network and Sharing Center -> Change advanced sharing settings
#       (or Win 11: Settings -> Network & internet -> Advanced network settings -> Advanced sharing settings)
#       -> "Turn on network discovery" and "Turn on file and printer sharing"
#
# Что изменено / What changed:
#   До / Before:    Службы FDResPub/SSDPSRV/upnphost/fdPHost в Manual, правила брандмауэра отключены
#   После / After:  Службы запущены и переведены в Automatic; активированы группы правил брандмауэра
#                   @FirewallAPI.dll,-28502 (File & Printer Sharing) и @FirewallAPI.dll,-32752 (Network Discovery)

$services = @('FDResPub','SSDPSRV','upnphost','fdPHost','LanmanServer')
foreach ($svcName in $services) {
    $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
    if ($svc) {
        Set-Service   -Name $svcName -StartupType Automatic -ErrorAction SilentlyContinue
        Start-Service -Name $svcName                        -ErrorAction SilentlyContinue
        Write-Host "Service started: $svcName"
    }
}

# --- Активировать правила брандмауэра через locale-independent Group ID ---
$groups = @('@FirewallAPI.dll,-28502', '@FirewallAPI.dll,-32752')
foreach ($grp in $groups) {
    try {
        Enable-NetFirewallRule -Group $grp -ErrorAction Stop
        Write-Host "Firewall group enabled: $grp"
    } catch {
        Write-Warning "Enable-NetFirewallRule failed for $grp : $_"
    }
}

Write-Host "Network discovery and file/printer sharing enabled."
