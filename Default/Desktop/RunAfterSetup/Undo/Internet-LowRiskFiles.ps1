# Восстановить стандартные предупреждения безопасности для файлов из Интернета
# Restore default Attachment Manager security warnings (Not Configured in gpedit.msc)
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc:
#   RU: Конфигурация пользователя -> Компоненты Windows -> Диспетчер вложений -> Не задано
#   EN: User Configuration -> Windows Components -> Attachment Manager -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$assocKey  = "Software\Microsoft\Windows\CurrentVersion\Policies\Associations"
$attachKey = "Software\Microsoft\Windows\CurrentVersion\Policies\Attachments"

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope User -Key $assocKey  -Name "LowRiskFileTypes"
    Remove-LocalGpoValue -Scope User -Key $attachKey -Name "SaveZoneInformation"
    Write-Host "Attachment Manager policies reset to Not Configured in gpedit.msc."
} else {
    Remove-ItemProperty -Path "HKCU:\$assocKey"  -Name "LowRiskFileTypes"    -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKCU:\$attachKey" -Name "SaveZoneInformation" -ErrorAction SilentlyContinue
    Write-Warning "Manual\LocalGpo.ps1 not found - removed from live registry only."
}
