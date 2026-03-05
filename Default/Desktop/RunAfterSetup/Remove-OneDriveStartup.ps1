# Убрать OneDrive из автозагрузки (сам OneDrive не удаляется)
#
# УРОВЕНЬ 1 - GUI:
#   Диспетчер задач (Ctrl+Shift+Esc) -> вкладка "Автозагрузка"
#   -> Microsoft OneDrive -> ПКМ -> Отключить

$lnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\OneDrive.lnk"
if (Test-Path $lnk) {
    Remove-Item $lnk -Force
    Write-Host "Removed OneDrive startup shortcut."
}
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" `
    -Name "OneDrive" -ErrorAction SilentlyContinue
Write-Host "OneDrive removed from startup."
Write-Host "To re-enable: Task Manager -> Startup -> Microsoft OneDrive -> Enable."
