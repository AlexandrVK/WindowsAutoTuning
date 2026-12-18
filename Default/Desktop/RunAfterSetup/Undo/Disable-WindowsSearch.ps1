# Включить службу Windows Search (индексация файлов)
# Re-enable and start Windows Search service
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Win+R -> services.msc -> «Windows Search» -> Тип запуска: Автоматически -> Запустить -> OK
#   EN: Win+R -> services.msc -> "Windows Search" -> Startup type: Automatic -> Start -> OK

Set-Service   -Name "WSearch" -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name "WSearch"                         -ErrorAction SilentlyContinue
Write-Host "Windows Search enabled."
