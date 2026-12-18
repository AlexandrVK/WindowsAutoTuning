# Восстановить только английскую раскладку клавиатуры (en-US)
# Restore English US (en-US) keyboard layout only
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Параметры (Win+I) -> Время и язык -> Язык (и регион) -> удалить лишние языки
#   EN: Settings (Win+I) -> Time & language -> Language (& region) -> remove extra languages

$langList = New-WinUserLanguageList -Language "en-US"
Set-WinUserLanguageList -LanguageList $langList -Force

Write-Host "Keyboard layouts restored: en-US only."
