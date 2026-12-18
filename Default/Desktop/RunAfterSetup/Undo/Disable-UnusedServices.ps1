# Восстановить службы MapsBroker и Fax к стандартным типам запуска Windows
# Restore MapsBroker and Fax services to Windows default startup types
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Win+R -> services.msc -> «Диспетчер скачанных карт» (Автоматически, отложенный запуск), «Факс» (Вручную)
#   EN: Win+R -> services.msc -> "Downloaded Maps Manager" (Automatic Delayed Start), "Fax" (Manual)

$svc = Get-Service -Name 'MapsBroker' -ErrorAction SilentlyContinue
if ($svc) {
    sc.exe config MapsBroker start= delayed-auto 2>&1 | Out-Null
    Write-Host "Service restored (Automatic Delayed Start): MapsBroker"
}

$svc = Get-Service -Name 'Fax' -ErrorAction SilentlyContinue
if ($svc) {
    Set-Service -Name 'Fax' -StartupType Manual -ErrorAction SilentlyContinue
    Write-Host "Service restored (Manual): Fax"
}
