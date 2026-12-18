# Установить схему электропитания «Высокая производительность» (только стационарные ПК / ВМ без батареи)
# Set power plan to "High performance" (desktop PCs / VMs without a battery only)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Панель управления -> Система и безопасность -> Электропитание -> «Высокая производительность»
#       (при необходимости раскрыть «Показать дополнительные схемы»)
#   EN: Control Panel -> System and Security -> Power Options -> "High performance"
#       (expand "Show additional plans" if hidden)
#
# Что изменено / What changed:
#   До / Before:    «Сбалансированная» / "Balanced" (381b4222-f694-41f0-9685-ff5bb260df2e)
#   После / After:  «Высокая производительность» / "High performance" (8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c)
#   На ноутбуках и планшетах (обнаружена батарея или мобильный ChassisType) схема НЕ меняется.

$desktopTypes = @(3, 4, 5, 6, 7, 13, 15, 16, 35, 36)
$mobileTypes  = @(8, 9, 10, 11, 12, 14, 30, 31, 32)

$chassis = @((Get-CimInstance -ClassName Win32_SystemEnclosure -ErrorAction SilentlyContinue).ChassisTypes)
$hasBattery = $null -ne (Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue | Select-Object -First 1)
Write-Host "ChassisTypes: $($chassis -join ', ') | HasBattery: $hasBattery"

$isMobile = $hasBattery
foreach ($t in $chassis) {
    if ($mobileTypes -contains $t) { $isMobile = $true; break }
}

$isDesktop = $false
if (-not $isMobile) {
    foreach ($t in $chassis) {
        if ($desktopTypes -contains $t -or $t -in @(1, 2)) { $isDesktop = $true; break }
    }
    if ($chassis.Count -eq 0) { $isDesktop = $true }
}

if ($isDesktop) {
    $guid = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
    $schemes = powercfg /list 2>&1 | Out-String

    if ($schemes -notmatch $guid) {
        Write-Host "High Performance scheme not listed. Attempting to restore via /duplicatescheme..."
        $dupOut = powercfg /duplicatescheme $guid 2>&1 | Out-String
        if ($LASTEXITCODE -eq 0 -and $dupOut -match '([0-9a-fA-F-]{36})') {
            $guid = $Matches[1]
            Write-Host "Duplicated scheme GUID: $guid"
        }
    }

    powercfg /setactive $guid 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $active = powercfg /getactivescheme
        Write-Host "Desktop PC detected. Active scheme: $active"
    } else {
        Write-Warning "Failed to activate High Performance scheme (possibly Modern Standby / S0 hardware restriction)."
    }
} else {
    Write-Host "Laptop/tablet detected (ChassisType=$($chassis -join ','), Battery=$hasBattery) - power scheme not changed."
    Write-Host "To set manually: Control Panel -> Power Options -> High performance."
}
