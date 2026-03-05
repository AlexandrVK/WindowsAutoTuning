# Скрыть иконку "Позвонить" (Meet Now) в системном трее
#
# УРОВЕНЬ 1 - GUI:
#   Скрыть: ПКМ на иконке Meet Now в трее -> Скрыть
#   Вернуть: ПКМ по панели задач -> "Показать кнопку Meet Now"
#
# HideSCAMeetNow: 0=показать, 1=скрыть

$key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
If (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
Set-ItemProperty -Path $key -Name "HideSCAMeetNow" -Type DWord -Value 1
Write-Host "Meet Now icon hidden."
Write-Host "To restore: right-click taskbar -> Show the Meet Now button."
