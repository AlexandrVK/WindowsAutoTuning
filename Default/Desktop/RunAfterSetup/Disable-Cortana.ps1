# Отключить Cortana и веб-поиск Bing из строки поиска / меню Пуск (Windows 10 и 11)
# Disable Cortana and Bing web search in Start Menu / Search box (Windows 10 & 11)
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в Registry.pol):
#   RU: Win+R -> gpedit.msc
#       1) Конфигурация компьютера -> Административные шаблоны -> Компоненты Windows -> Поиск:
#          - «Разрешить Cortana»                                                -> Отключено
#          - «Разрешить Cortana на экране блокировки»                           -> Отключено
#          - «Разрешить поиску и Cortana использовать данные о местоположении»  -> Отключено
#          - «Не искать в Интернете и не отображать результаты из Интернета...» -> Включено
#          - «Разрешить поиск в Интернете»                                      -> Отключено
#       2) Конфигурация пользователя -> Административные шаблоны -> Компоненты Windows -> Проводник:
#          - «Отключить отображение последних поисковых запросов в поле поиска проводника» -> Включено
#   EN: Win+R -> gpedit.msc
#       1) Computer Configuration -> Administrative Templates -> Windows Components -> Search:
#          - "Allow Cortana"                                                    -> Disabled
#          - "Allow Cortana above lock screen"                                  -> Disabled
#          - "Allow search and Cortana to use location"                         -> Disabled
#          - "Do not allow web search"                                          -> Enabled
#          - "Don't search the web or display web results in Search"            -> Enabled
#       2) User Configuration -> Administrative Templates -> Windows Components -> File Explorer:
#          - "Turn off display of recent search entries in the File Explorer search box" -> Enabled
#
# Что изменено / What changed:
#   До / Before:    Все 6 политик = Не задано (Not Configured)
#   После / After:  AllowCortana=0, AllowCortanaAboveLock=0, AllowSearchToUseLocation=0,
#                   DisableWebSearch=1, ConnectedSearchUseWeb=0 (Machine),
#                   DisableSearchBoxSuggestions=1 (User)

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$machineKey = "SOFTWARE\Policies\Microsoft\Windows\Windows Search"
$userKey    = "SOFTWARE\Policies\Microsoft\Windows\Explorer"

$machineVals = @(
    @{ Name = "AllowCortana";             Value = 0 },
    @{ Name = "AllowCortanaAboveLock";    Value = 0 },
    @{ Name = "AllowSearchToUseLocation"; Value = 0 },
    @{ Name = "DisableWebSearch";         Value = 1 },
    @{ Name = "ConnectedSearchUseWeb";    Value = 0 }
)

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    foreach ($v in $machineVals) {
        Set-LocalGpoValue -Scope Machine -Key $machineKey -Name $v.Name -Type DWord -Value $v.Value
    }
    Set-LocalGpoValue -Scope User -Key $userKey -Name "DisableSearchBoxSuggestions" -Type DWord -Value 1
    Write-Host "Cortana and Bing web search disabled via Local Group Policy (visible in gpedit.msc)."
} else {
    $mPath = "HKLM:\$machineKey"
    if (-not (Test-Path $mPath)) { New-Item -Path $mPath -Force | Out-Null }
    foreach ($v in $machineVals) { Set-ItemProperty -Path $mPath -Name $v.Name -Type DWord -Value $v.Value }
    $uPath = "HKCU:\$userKey"
    if (-not (Test-Path $uPath)) { New-Item -Path $uPath -Force | Out-Null }
    Set-ItemProperty -Path $uPath -Name "DisableSearchBoxSuggestions" -Type DWord -Value 1
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
