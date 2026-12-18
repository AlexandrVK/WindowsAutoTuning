# Переместить кнопку «Пуск» в левый угол панели задач (только Windows 11)
# Align Windows 11 taskbar / Start button to the Left (Windows 11 only)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Параметры (Win+I) -> Персонализация -> Панель задач -> Поведение панели задач
#       -> «Выравнивание панели задач»: По левому краю
#   EN: Settings (Win+I) -> Personalization -> Taskbar -> Taskbar behaviors
#       -> "Taskbar alignment": Left
#
# Что изменено / What changed:
#   До / Before:    HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -> TaskbarAl = 1 (по центру / Center)
#   После / After:  TaskbarAl = 0 (по левому краю / Left; на Windows 10 пропускается автоматически)

$build = [System.Environment]::OSVersion.Version.Build
$major = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentMajorVersionNumber

if ($major -ge 11 -or $build -ge 22000) {
    $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $key -Name "TaskbarAl" -Type DWord -Value 0
    Write-Host "Windows 11: Start button moved to left (TaskbarAl=0)."
    Write-Host "To revert: Settings -> Personalization -> Taskbar -> Taskbar alignment."
} else {
    Write-Host "Windows 10 or below - setting not applied."
}
