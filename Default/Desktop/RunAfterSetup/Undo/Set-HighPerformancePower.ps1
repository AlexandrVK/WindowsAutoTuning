# Восстановить схему электропитания "Сбалансированная"
# УРОВЕНЬ 1 - GUI: Панель управления -> Электропитание -> Сбалансированная

$guid = "381b4222-f694-41f0-9685-ff5bb260df2e"
powercfg /setactive $guid
Write-Host "Power scheme restored: Balanced ($guid)."
