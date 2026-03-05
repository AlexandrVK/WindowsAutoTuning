# Отключить службу Windows Search (индексация файлов)
# Поиск через Win+S продолжает работать, но без индекса
#
# УРОВЕНЬ 1 - GUI:
#   services.msc -> "Windows Search" -> двойной клик
#   Тип запуска: Отключена -> Остановить -> OK

Stop-Service  -Name "WSearch" -Force                -ErrorAction SilentlyContinue
Set-Service   -Name "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "Windows Search disabled."
