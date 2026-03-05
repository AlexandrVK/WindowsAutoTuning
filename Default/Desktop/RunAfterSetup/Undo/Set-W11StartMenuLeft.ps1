# Вернуть кнопку Пуск по центру панели задач (только Windows 11)
# УРОВЕНЬ 1 - GUI: Параметры -> Персонализация -> Панель задач -> Поведение -> По центру

$build = [System.Environment]::OSVersion.Version.Build
$major = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentMajorVersionNumber

if ($major -ge 11 -or $build -ge 22000) {
    $key = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
    Set-ItemProperty -Path $key -Name "TaskbarAl" -Type DWord -Value 1
    Write-Host "Start button centered (TaskbarAl=1)."
} else {
    Write-Host "Windows 10 - not applicable."
}
