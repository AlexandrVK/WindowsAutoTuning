# Удалить символическую ссылку C:\Тemp (буква Т — кириллическая)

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
