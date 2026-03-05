# Показать иконку Meet Now в системном трее
# УРОВЕНЬ 1 - GUI: ПКМ по панели задач -> Показать кнопку Meet Now

$key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
Set-ItemProperty -Path $key -Name "HideSCAMeetNow" -Type DWord -Value 0
Write-Host "Meet Now icon restored."
