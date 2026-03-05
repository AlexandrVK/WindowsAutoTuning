# Переместить кнопку Пуск в левый угол панели задач (только Windows 11)
#
# УРОВЕНЬ 1 - GUI (Windows 11):
#   Параметры (Win+I) -> Персонализация -> Панель задач
#   -> Поведение панели задач -> Выравнивание панели задач: По левому краю
#
# Скрипт применяет настройку только на Windows 11 (сборка >= 22000).
# На Windows 10 завершается без изменений.
#
# Реестр: HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced -> TaskbarAl
#   0 = по левому краю, 1 = по центру (по умолчанию в Windows 11)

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
