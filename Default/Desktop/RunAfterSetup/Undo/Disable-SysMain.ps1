# Включить службу SysMain (Superfetch)
# УРОВЕНЬ 1 - GUI: services.msc -> SysMain -> Тип запуска: Автоматически

Set-Service  -Name "SysMain" -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name "SysMain"                        -ErrorAction SilentlyContinue
Write-Host "SysMain enabled."
