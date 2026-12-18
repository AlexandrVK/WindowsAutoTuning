# Снять предупреждения безопасности при открытии файлов, загруженных из Интернета
# Suppress "Open File - Security Warning" for downloaded files and disable Zone.Identifier mark
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в User\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация пользователя -> Административные шаблоны
#       -> Компоненты Windows -> Диспетчер вложений:
#       - «Список включения для типов файлов с низким уровнем риска» -> Включено (список расширений)
#       - «Не сохранять сведения о зоне происхождения вложений»      -> Включено
#   EN: Win+R -> gpedit.msc -> User Configuration -> Administrative Templates
#       -> Windows Components -> Attachment Manager:
#       - "Inclusion list for low file types"                      -> Enabled (extensions list)
#       - "Do not preserve zone information in file attachments"   -> Enabled
#
# Что изменено / What changed:
#   До / Before:    Обе политики = Не задано (Not Configured)
#   После / After:  LowRiskFileTypes задан, SaveZoneInformation = 1

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$assocKey  = "Software\Microsoft\Windows\CurrentVersion\Policies\Associations"
$attachKey = "Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"
$lowRisk   = ".zip;.rar;.nfo;.txt;.exe;.bat;.com;.cmd;.reg;.msi;.htm;.html;.gif;.bmp;.jpg;.avi;.mpg;.mpeg;.mov;.mp3;.m3u;.wav;"

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope User -Key $assocKey  -Name "LowRiskFileTypes"    -Type String -Value $lowRisk
    Set-LocalGpoValue -Scope User -Key $attachKey -Name "SaveZoneInformation" -Type DWord  -Value 1
    Write-Host "Attachment Manager low-risk policies configured via Local Group Policy (visible in gpedit.msc)."
} else {
    if (-not (Test-Path "HKCU:\$assocKey"))  { New-Item -Path "HKCU:\$assocKey"  -Force | Out-Null }
    if (-not (Test-Path "HKCU:\$attachKey")) { New-Item -Path "HKCU:\$attachKey" -Force | Out-Null }
    Set-ItemProperty -Path "HKCU:\$assocKey"  -Name "LowRiskFileTypes"    -Type String -Value $lowRisk
    Set-ItemProperty -Path "HKCU:\$attachKey" -Name "SaveZoneInformation" -Type DWord  -Value 1
    Write-Warning "Manual\LocalGpo.ps1 not found - applied to live registry only."
}
