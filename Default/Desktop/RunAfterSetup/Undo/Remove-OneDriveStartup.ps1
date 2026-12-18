# Восстановить Microsoft OneDrive в автозагрузке (ключ Run + статус «Включено» в StartupApproved)
# Restore Microsoft OneDrive in Windows startup (Run key + Enabled status in StartupApproved)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI:
#   RU: Диспетчер задач (Ctrl+Shift+Esc) -> Автозагрузка -> Microsoft OneDrive -> Включить
#   EN: Task Manager (Ctrl+Shift+Esc) -> Startup (apps) -> Microsoft OneDrive -> Enable

$enabledBytes = [byte[]]@(0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00)
$approvedUser = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
if (Test-Path $approvedUser) {
    Set-ItemProperty -Path $approvedUser -Name "OneDrive" -Type Binary -Value $enabledBytes -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $approvedUser -Name "OneDriveSetup" -ErrorAction SilentlyContinue
}

$candidates = @(
    "$env:LOCALAPPDATA\Microsoft\OneDrive\OneDrive.exe",
    "$env:ProgramFiles\Microsoft OneDrive\OneDrive.exe",
    "${env:ProgramFiles(x86)}\Microsoft OneDrive\OneDrive.exe"
)
$exe = $candidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

if ($exe) {
    $runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
    if (-not (Test-Path $runKey)) { New-Item -Path $runKey -Force | Out-Null }
    Set-ItemProperty -Path $runKey -Name "OneDrive" -Value "`"$exe`" /background" -Type String
    Write-Host "OneDrive restored and enabled in startup Run key: $exe"
} else {
    Write-Warning "OneDrive.exe not found in standard user or machine locations."
}
