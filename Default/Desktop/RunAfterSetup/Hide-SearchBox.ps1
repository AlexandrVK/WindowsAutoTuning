# Скрыть поле поиска с панели задач (Win+S продолжает работать)
#
# УРОВЕНЬ 1 - GUI:
#   ПКМ по панели задач -> Поиск -> Скрыто
#
# SearchboxTaskbarMode: 0=скрыто, 1=только иконка, 2=полное поле (по умолчанию)

Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" `
    -Name "SearchboxTaskbarMode" -Type DWord -Value 0
Write-Host "Search box hidden (SearchboxTaskbarMode=0)."
Write-Host "To restore: right-click taskbar -> Search."
