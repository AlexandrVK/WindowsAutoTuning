# Включить службу SysMain (Superfetch)
# Re-enable and start SysMain (Superfetch) service
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Win+R -> services.msc -> «SysMain» -> Тип запуска: Автоматически -> Запустить -> OK
#   EN: Win+R -> services.msc -> "SysMain" -> Startup type: Automatic -> Start -> OK

Set-Service  -Name "SysMain" -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name "SysMain"                        -ErrorAction SilentlyContinue
Write-Host "SysMain enabled."
