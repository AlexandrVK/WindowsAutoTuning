# Восстановить Cortana и веб-поиск Bing (вернуть политики в состояние «Не задано»)
# Restore Cortana and Bing web search (reset policies to "Not Configured" in gpedit.msc)
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Компоненты Windows -> Поиск / Проводник -> Не задано
#   EN: Windows Components -> Search / File Explorer -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$machineKey = "SOFTWARE\Policies\Microsoft\Windows\Windows Search"
$userKey    = "SOFTWARE\Policies\Microsoft\Windows\Explorer"
$names      = @("AllowCortana", "AllowCortanaAboveLock", "AllowSearchToUseLocation", "DisableWebSearch", "ConnectedSearchUseWeb")

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    foreach ($n in $names) { Remove-LocalGpoValue -Scope Machine -Key $machineKey -Name $n }
    Remove-LocalGpoValue -Scope User -Key $userKey -Name "DisableSearchBoxSuggestions"
    Write-Host "Cortana and Bing web search policies reset to Not Configured in gpedit.msc."
} else {
    foreach ($n in $names) { Remove-ItemProperty -Path "HKLM:\$machineKey" -Name $n -ErrorAction SilentlyContinue }
    Remove-ItemProperty -Path "HKCU:\$userKey" -Name "DisableSearchBoxSuggestions" -ErrorAction SilentlyContinue
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
