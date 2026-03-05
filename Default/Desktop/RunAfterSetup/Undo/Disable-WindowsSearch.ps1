# Включить службу Windows Search
# УРОВЕНЬ 1 - GUI: services.msc -> Windows Search -> Автоматически

Set-Service   -Name "WSearch" -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name "WSearch"                         -ErrorAction SilentlyContinue
Write-Host "Windows Search enabled."
