# Установить схему электропитания "Высокая производительность"
# Применяется только на стационарных ПК (Desktop/Tower)
# На ноутбуках и планшетах НЕ применяется —
# высокая производительность сокращает время работы от батареи
#
# УРОВЕНЬ 1 - GUI:
#   Панель управления -> Электропитание
#   -> Выбрать "Высокая производительность"
#   (если не видно: "Показать дополнительные схемы")
#
# Определение типа: Win32_SystemEnclosure -> ChassisTypes
#   3,4,5,6,7,13,15,16 = Desktop/Tower/Mini-Tower
#   8,9,10,14 = Laptop/Notebook/Tablet
# До изменения: "Сбалансированная" (381b4222-f694-41f0-9685-ff5bb260df2e)
# После:        "Высокая производительность" (8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c)

$desktopTypes = @(3, 4, 5, 6, 7, 13, 15, 16)
$chassis = (Get-CimInstance -ClassName Win32_SystemEnclosure).ChassisTypes
Write-Host "ChassisTypes: $chassis"

$isDesktop = $false
foreach ($t in $chassis) {
    if ($desktopTypes -contains $t) { $isDesktop = $true; break }
}

if ($isDesktop) {
    $guid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
    powercfg /setactive $guid
    $active = powercfg /getactivescheme
    Write-Host "Desktop PC detected. Active scheme: $active"
} else {
    Write-Host "Laptop/tablet detected (ChassisType=$chassis) - power scheme not changed."
    Write-Host "To set manually: Control Panel -> Power Options -> High performance."
}
