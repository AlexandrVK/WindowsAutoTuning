# Создать символическую ссылку C:\Тemp (кириллическая «Т», U+0422) -> %TEMP% текущего пользователя
# Create symbolic link C:\Тemp (Cyrillic "Т", U+0422) -> current user's %TEMP%
#
# УРОВЕНЬ 3 / LEVEL 3 — Прямая команда скриптом (GUI / gpedit аналога нет / no GUI or gpedit equivalent):
#   RU: Позволяет быстро открывать и очищать папку %TEMP% из корня C:\ без конфликта
#       с реальной латинской папкой C:\Temp, которую может создать сторонний софт.
#       Просмотр/удаление в Проводнике: C:\Тemp (удаление ссылки не затрагивает исходный %TEMP%).
#   EN: Provides quick manual access to %TEMP% from C:\ without conflicting with a Latin
#       C:\Temp folder created by third-party software.
#       View/remove in File Explorer: C:\Тemp (deleting the symlink keeps real %TEMP% intact).
#
# Что изменено / What changed:
#   До / Before:    Ссылка C:\Тemp отсутствует (not present)
#   После / After:  C:\Тemp (U+0422) -> C:\Users\<user>\AppData\Local\Temp

$cyrT       = [char]0x0422
$linkPath   = "C:\$($cyrT)emp"
$targetPath = $env:TEMP

if (Test-Path $linkPath) {
    $item = Get-Item $linkPath -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        [System.IO.Directory]::Delete($linkPath) | Out-Null
        Write-Host "Existing symlink removed: $linkPath"
    } else {
        Write-Warning "$linkPath exists and is not a symlink. Skipping."
        exit 1
    }
}

New-Item -ItemType SymbolicLink -Path $linkPath -Target $targetPath | Out-Null
Write-Host "Symlink created: $linkPath -> $targetPath"
