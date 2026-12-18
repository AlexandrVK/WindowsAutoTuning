# Включить виджет «Новости и интересы» (Windows 10) / «Мини-приложения (Widgets)» (Windows 11)
# Restore "News and Interests" (Windows 10) / "Widgets" taskbar button (Windows 11)
#
# Windows 11 (Уровень 1 — GUI): Settings -> Personalization -> Taskbar -> Widgets -> On
# Windows 10 (Уровень 2 — gpedit.msc): News and interests -> Enable news and interests -> Not Configured

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope Machine -Key "SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" -Name "EnableFeeds"
    Remove-LocalGpoValue -Scope Machine -Key "SOFTWARE\Policies\Microsoft\Dsh"                   -Name "AllowNewsAndInterests"
} else {
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" -Name "EnableFeeds"           -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh"                   -Name "AllowNewsAndInterests" -ErrorAction SilentlyContinue
}

$build = [System.Environment]::OSVersion.Version.Build
if ($build -ge 22000) {
    $advPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    if (-not (Test-Path $advPath)) { New-Item -Path $advPath -Force | Out-Null }
    Set-ItemProperty -Path $advPath -Name "TaskbarDa" -Type DWord -Value 1
    Write-Host "Windows 11: Widgets restored on taskbar (TaskbarDa=1)."
} else {
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500

    $feedsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds"
    if (-not (Test-Path $feedsPath)) { New-Item -Path $feedsPath -Force | Out-Null }
    Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarViewMode"    -Type DWord -Value 0
    Set-ItemProperty -Path $feedsPath -Name "ShellFeedsTaskbarOpenOnHover" -Type DWord -Value 1

    Start-Sleep -Milliseconds 700
    if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
        Start-Process explorer.exe
    }
    Write-Host "Windows 10: News and Interests restored (policy reset to Not Configured)."
}
