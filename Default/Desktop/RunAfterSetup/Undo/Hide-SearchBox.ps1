# Восстановить строку поиска на панели задач
# УРОВЕНЬ 1 - GUI: ПКМ по панели задач -> Поиск -> Показать поле поиска

Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" `
    -Name "SearchboxTaskbarMode" -Type DWord -Value 2
Write-Host "Search box restored (SearchboxTaskbarMode=2)."
