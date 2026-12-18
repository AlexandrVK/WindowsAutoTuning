# Установить раскладки клавиатуры: английская US (основная), русская, украинская
# Set keyboard input languages: English US (primary), Russian, Ukrainian
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU (Win 10): Параметры (Win+I) -> Время и язык -> Язык -> «Предпочитаемые языки» -> «+ Добавление языка»
#   RU (Win 11): Параметры (Win+I) -> Время и язык -> Язык и регион -> «Предпочитаемые языки» -> «Добавить язык»
#   EN (Win 10): Settings (Win+I) -> Time & Language -> Language -> "Preferred languages" -> "+ Add a language"
#   EN (Win 11): Settings (Win+I) -> Time & language -> Language & region -> "Preferred languages" -> "Add a language"
#
# Что изменено / What changed:
#   До / Before:    Язык(и) ввода как при установке Windows
#   После / After:  Set-WinUserLanguageList -> en-US (1-я), ru-RU (2-я), uk-UA (3-я)

$langList = New-WinUserLanguageList -Language "en-US"
$langList.Add("ru-RU")
$langList.Add("uk-UA")
Set-WinUserLanguageList -LanguageList $langList -Force

Write-Host "Keyboard layouts configured: en-US, ru-RU, uk-UA."
