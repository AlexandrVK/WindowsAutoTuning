# Включить виджет "Новости и интересы"
# УРОВЕНЬ 1 - GUI: ПКМ по панели задач -> Новости и интересы

$feedsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds"
If (-not (Test-Path $feedsPath)) { New-Item -Path $feedsPath -Force | Out-Null }
Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarViewMode"    -Type DWord -Value 0
Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarOpenOnHover" -Type DWord -Value 1

$policyPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds"
Remove-ItemProperty -Path $policyPath -Name "EnableFeeds" -ErrorAction SilentlyContinue

Write-Host "News and Interests restored."
