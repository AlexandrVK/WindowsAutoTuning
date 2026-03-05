# Восстановить OneDrive в автозагрузке
# УРОВЕНЬ 1 - GUI: Диспетчер задач -> Автозагрузка -> OneDrive -> Включить

$p = "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe"
if (Test-Path $p) {
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" `
        -Name "OneDrive" -Value "`"$p`" /background" -Type String
    Write-Host "OneDrive restored in startup Run key: $p"
} else {
    Write-Host "OneDrive.exe not found at: $p"
}
$lnkDir = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
$lnk    = "$lnkDir\OneDrive.lnk"
if (-not (Test-Path $lnk) -and (Test-Path $p)) {
    $wsh = New-Object -ComObject WScript.Shell
    $sc  = $wsh.CreateShortcut($lnk)
    $sc.TargetPath = $p
    $sc.Arguments  = "/background"
    $sc.Save()
    Write-Host "OneDrive startup shortcut created."
}
