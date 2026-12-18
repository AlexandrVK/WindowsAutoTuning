# Вернуть часовой пояс Москвы: Russian Standard Time (UTC+03:00)
# Set time zone to Moscow: Russian Standard Time (UTC+03:00)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Параметры (Win+I) -> Время и язык -> Дата и время -> Часовой пояс
#   EN: Settings (Win+I) -> Time & language -> Date & time -> Time zone

tzutil /s "Russian Standard Time"
Write-Host "Timezone set to Russian Standard Time (UTC+3)."
