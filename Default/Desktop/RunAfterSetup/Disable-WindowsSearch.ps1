# Отключить службу Windows Search (фоновая индексация файлов; поиск Win+S продолжает работать)
# Disable Windows Search indexing service (Win+S search continues to work without index)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Win+R -> services.msc -> «Windows Search» (WSearch) -> двойной клик -> Тип запуска: Отключена -> Остановить -> OK
#   EN: Win+R -> services.msc -> "Windows Search" (WSearch) -> double-click -> Startup type: Disabled -> Stop -> OK
#
# Что изменено / What changed:
#   До / Before:    WSearch = Автоматически (отложенный запуск) / Automatic (Delayed Start)
#   После / After:  WSearch = Отключена (Disabled), остановлена

Stop-Service  -Name "WSearch" -Force                -ErrorAction SilentlyContinue
Set-Service   -Name "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue
Write-Host "Windows Search disabled."
