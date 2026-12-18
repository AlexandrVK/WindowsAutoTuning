# Восстановить схему электропитания «Сбалансированная»
# Restore "Balanced" power scheme
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Панель управления -> Электропитание -> «Сбалансированная»
#   EN: Control Panel -> Power Options -> "Balanced"

$guid = "381b4222-f694-41f0-9685-ff5bb260df2e"
powercfg /setactive $guid
Write-Host "Power scheme restored: Balanced ($guid)."
