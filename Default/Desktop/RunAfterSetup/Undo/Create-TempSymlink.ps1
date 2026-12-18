# Удалить символическую ссылку C:\Тemp (кириллическая «Т», U+0422), не затрагивая реальный %TEMP%
# Remove symbolic link C:\Тemp (Cyrillic "Т", U+0422) without touching the real %TEMP% folder
#
# УРОВЕНЬ 3 / LEVEL 3 — Прямая команда скриптом (или удаление ссылки в Проводнике / delete link in Explorer)

$cyrT     = [char]0x0422
$linkPath = "C:\$($cyrT)emp"

if (Test-Path $linkPath) {
    $item = Get-Item $linkPath -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        [System.IO.Directory]::Delete($linkPath) | Out-Null
        Write-Host "Symlink removed: $linkPath"
    } else {
        Write-Warning "$linkPath exists but is not a symlink. Skipping."
    }
} else {
    Write-Host "$linkPath not found - nothing to do."
}
