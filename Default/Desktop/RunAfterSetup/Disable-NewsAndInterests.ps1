# Отключить виджет "Новости и интересы" на панели задач
#
# УРОВЕНЬ 2 - gpedit (надёжный метод на Pro):
#   gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#   -> Компоненты Windows -> Новости и интересы
#   -> "Включить новости и интересы на панели задач" -> Отключено
#
# Прямая запись в HKCU\...\Feeds не работает на 22H2 — Explorer.exe
# блокирует ключ и немедленно сбрасывает значение обратно.
# Поэтому используем Policy ветку (HKLM) — она имеет приоритет
# и Explorer её не перезаписывает.
#
# EnableFeeds: 1=включено, 0=отключено

# Policy ветка — основной рабочий метод на Pro
$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds"
If (-not (Test-Path $policyPath)) { New-Item -Path $policyPath -Force | Out-Null }
Set-ItemProperty -Path $policyPath -Name "EnableFeeds" -Type DWord -Value 0

# HKCU — пишем пока Explorer убит, иначе он сразу перезапишет
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500

$feedsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds"
If (-not (Test-Path $feedsPath)) { New-Item -Path $feedsPath -Force | Out-Null }
Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarViewMode"    -Type DWord -Value 2
Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarOpenOnHover" -Type DWord -Value 0

Start-Process explorer
Write-Host "News and Interests disabled."
