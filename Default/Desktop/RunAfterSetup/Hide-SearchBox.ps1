# Скрыть поле/кнопку поиска на панели задач (горячая клавиша Win+S продолжает работать)
# Hide the search box / icon on the taskbar (Win+S shortcut continues to work)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU (Win 10): ПКМ по панели задач -> Поиск -> Скрыто
#   RU (Win 11): Параметры (Win+I) -> Персонализация -> Панель задач -> Поиск -> Скрыть
#   EN (Win 10): Right-click taskbar -> Search -> Hidden
#   EN (Win 11): Settings (Win+I) -> Personalization -> Taskbar -> Search -> Hide
#
# Что изменено / What changed:
#   До / Before:    HKCU\Software\Microsoft\Windows\CurrentVersion\Search -> SearchboxTaskbarMode = 2 (полное поле / Search box)
#   После / After:  SearchboxTaskbarMode = 0 (скрыто / Hidden; 1 = только иконка / Icon only)

$searchPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"
if (-not (Test-Path $searchPath)) { New-Item -Path $searchPath -Force | Out-Null }
Set-ItemProperty -Path $searchPath -Name "SearchboxTaskbarMode" -Type DWord -Value 0
Write-Host "Search box hidden (SearchboxTaskbarMode=0)."
Write-Host "To restore: right-click taskbar -> Search."
