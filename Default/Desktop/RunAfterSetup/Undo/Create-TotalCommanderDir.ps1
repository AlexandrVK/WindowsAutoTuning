# Удалить каталог Total Commander (только если пустой)

$is64bit = [Environment]::Is64BitOperatingSystem
$tcPath  = if ($is64bit) { "C:\Program Files (x86)\Total Commander" } `
                         else { "C:\Program Files\Total Commander" }

if (-not (Test-Path $tcPath)) {
    Write-Host "Directory not found: $tcPath"
    exit 0
}
$contents = Get-ChildItem $tcPath -Force
if ($contents.Count -eq 0) {
    Remove-Item $tcPath -Force
    Write-Host "Directory removed: $tcPath"
} else {
    Write-Warning "Directory not empty ($($contents.Count) items) - skipping: $tcPath"
}
