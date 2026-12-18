# Отключить неиспользуемые службы: Диспетчер скачанных карт (MapsBroker) и Факс (Fax)
# Disable unused services: Downloaded Maps Manager (MapsBroker) and Fax
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Win+R -> services.msc
#       - «Диспетчер скачанных карт» (MapsBroker) -> двойной клик -> Тип запуска: Отключена -> Остановить -> OK
#       - «Факс» (Fax)                            -> двойной клик -> Тип запуска: Отключена -> Остановить -> OK
#   EN: Win+R -> services.msc
#       - "Downloaded Maps Manager" (MapsBroker)  -> double-click -> Startup type: Disabled -> Stop -> OK
#       - "Fax" (Fax)                             -> double-click -> Startup type: Disabled -> Stop -> OK
#
# Что изменено / What changed:
#   До / Before:    MapsBroker = Automatic (Delayed Start), Fax = Manual
#   После / After:  MapsBroker = Disabled (Stopped),        Fax = Disabled (Stopped)
#   (DiagTrack и dmwappushservice управляются отдельно в Privacy-Telemetry.ps1)

$services = @('MapsBroker', 'Fax')
foreach ($svcName in $services) {
    $svc = Get-Service -Name $svcName -ErrorAction SilentlyContinue
    if ($svc) {
        Stop-Service -Name $svcName -Force                -ErrorAction SilentlyContinue
        Set-Service  -Name $svcName -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "Service disabled: $svcName"
    } else {
        Write-Host "Service not present (skipped): $svcName"
    }
}
