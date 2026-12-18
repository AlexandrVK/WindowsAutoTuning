# Восстановить строку поиска на панели задач
# Restore the search box on the taskbar
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU (Win 10): ПКМ по панели задач -> Поиск -> Показать поле поиска  |  (Win 11): Параметры -> Панель задач -> Поиск
#   EN (Win 10): Right-click taskbar -> Search -> Show search box      |  (Win 11): Settings -> Taskbar -> Search

$searchPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search"
if (-not (Test-Path $searchPath)) { New-Item -Path $searchPath -Force | Out-Null }
Set-ItemProperty -Path $searchPath -Name "SearchboxTaskbarMode" -Type DWord -Value 2
Write-Host "Search box restored (SearchboxTaskbarMode=2)."
