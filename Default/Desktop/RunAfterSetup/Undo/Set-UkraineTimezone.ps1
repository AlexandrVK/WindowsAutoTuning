# Вернуть часовой пояс Москвы (UTC+3)
# УРОВЕНЬ 1 - GUI: Параметры -> Время и язык -> Дата и время -> Часовой пояс

tzutil /s "Russian Standard Time"
Write-Host "Timezone set to Russian Standard Time (UTC+3)."
