# Создание символической ссылки C:\Тemp -> %TEMP% текущего пользователя
# Буква "Т" в имени — кириллическая (U+0422), визуально идентична латинской T
# Цель: C:\Users\<username>\AppData\Local\Temp
#
# Путь задаётся через [char]0x0422 — не зависит от кодировки файла при запуске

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
