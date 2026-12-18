# Убрать Microsoft OneDrive из автозагрузки (сам OneDrive не удаляется)
# Remove/disable Microsoft OneDrive in Windows startup (does not uninstall OneDrive)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Диспетчер задач (Ctrl+Shift+Esc) -> вкладка «Автозагрузка» (в Win 11: «Автозагрузка приложений»)
#       -> Microsoft OneDrive -> ПКМ -> Отключить
#   EN: Task Manager (Ctrl+Shift+Esc) -> "Startup" tab (Win 11: "Startup apps")
#       -> Microsoft OneDrive -> Right-click -> Disable
#
# Что изменено / What changed:
#   До / Before:    OneDriveSetup (первый вход) / OneDrive в автозагрузке активны
#   После / After:  1) Остановлены запущенные процессы OneDriveSetup / OneDrive (защита от гонки при первом входе,
#                      когда OneDriveSetup.exe успевает пересоздать ключ Run после удаления)
#                   2) В StartupApproved\Run записан флаг отключения (03 00 ...) для OneDrive и OneDriveSetup —
#                      это точный механизм Диспетчера задач: даже если OneDrive пересоздаст ключ Run,
#                      Windows НЕ запустит его, а в Диспетчере задач статус будет «Отключено» (можно включить в GUI)
#                   3) Удалены ярлык Startup\OneDrive.lnk и одноразовый установщик OneDriveSetup из Run

# 1. Остановить OneDriveSetup / OneDrive до чистки реестра (устраняет race condition при первом входе!)
foreach ($proc in @('OneDriveSetup', 'OneDrive')) {
    if (Get-Process -Name $proc -ErrorAction SilentlyContinue) {
        Stop-Process -Name $proc -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped running process: $proc"
    }
}

# 2. Удалить ярлык автозагрузки Startup\OneDrive.lnk (если есть)
$lnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\OneDrive.lnk"
if (Test-Path $lnk) {
    Remove-Item $lnk -Force -ErrorAction SilentlyContinue
    Write-Host "Removed OneDrive startup shortcut."
}

# 3. Записать флаг отключения в StartupApproved\Run (точный эквивалент "Отключить" в Диспетчере задач!)
#    Байт 0x03 = отключено пользователем; 0x02 = включено.
$disabledBytes = [byte[]]@(0x03, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00)
$approvedUser  = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"
if (-not (Test-Path $approvedUser)) { New-Item -Path $approvedUser -Force | Out-Null }
Set-ItemProperty -Path $approvedUser -Name "OneDrive"      -Type Binary -Value $disabledBytes
Set-ItemProperty -Path $approvedUser -Name "OneDriveSetup" -Type Binary -Value $disabledBytes
Write-Host "Marked OneDrive & OneDriveSetup as Disabled in HKCU StartupApproved\Run."

# 4. Убрать одноразовый установщик OneDriveSetup из HKCU\...\Run (чтобы не ставился при следующем входе)
#    и отключить в HKLM StartupApproved, если OneDrive установлен per-machine
$hkcuRun = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
foreach ($val in @("OneDriveSetup", "OneDrive")) {
    if (Get-ItemProperty -Path $hkcuRun -Name $val -ErrorAction SilentlyContinue) {
        Remove-ItemProperty -Path $hkcuRun -Name $val -ErrorAction SilentlyContinue
        Write-Host "Removed $hkcuRun -> $val"
    }
}

$hklmRuns = @(
    @{ Run = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run";             Approved = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" },
    @{ Run = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run"; Approved = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32" }
)
foreach ($pair in $hklmRuns) {
    foreach ($val in @("OneDrive", "OneDriveSetup")) {
        if (Get-ItemProperty -Path $pair.Run -Name $val -ErrorAction SilentlyContinue) {
            if (-not (Test-Path $pair.Approved)) { New-Item -Path $pair.Approved -Force | Out-Null }
            Set-ItemProperty -Path $pair.Approved -Name $val -Type Binary -Value $disabledBytes
            Remove-ItemProperty -Path $pair.Run -Name $val -ErrorAction SilentlyContinue
            Write-Host "Disabled and removed $($pair.Run) -> $val"
        }
    }
}

Write-Host "OneDrive disabled in startup."
Write-Host "To re-enable: Task Manager -> Startup -> Microsoft OneDrive -> Enable (or run Undo\Remove-OneDriveStartup.ps1)."
