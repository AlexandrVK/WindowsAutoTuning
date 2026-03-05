# Отключить службу SysMain (Superfetch) — только если системный диск SSD
# На HDD SysMain полезен (предзагрузка данных), на SSD создаёт лишние операции записи
#
# УРОВЕНЬ 1 - GUI:
#   services.msc -> "SysMain" -> двойной клик
#   Тип запуска: Отключена -> Остановить -> OK

$sysDrive = $env:SystemDrive.TrimEnd(':')
$disk = $null

try {
    $partition = Get-Partition -DriveLetter $sysDrive -ErrorAction Stop
    $disk = Get-PhysicalDisk | Where-Object {
        ($_ | Get-Disk | Get-Partition | Where-Object DriveLetter -eq $sysDrive)
    } | Select-Object -First 1
} catch {
    Write-Warning "Get-Partition failed: $_"
}

$isSSD = $false

if ($disk) {
    Write-Host "System disk: $($disk.FriendlyName), MediaType: $($disk.MediaType)"
    if ($disk.MediaType -eq "SSD" -or $disk.MediaType -eq 4) { $isSSD = $true }
} else {
    try {
        $systemDiskIndex = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='${sysDrive}:'" |
            Get-CimAssociatedInstance -ResultClassName Win32_DiskPartition |
            Get-CimAssociatedInstance -ResultClassName Win32_DiskDrive).Index
        $ssdIndexes = (Get-CimInstance -Namespace root\microsoft\windows\storage `
            -ClassName MSFT_PhysicalDisk |
            Where-Object { $_.MediaType -eq 4 }).DeviceId |
            ForEach-Object { [int]($_ -replace '\\\.\\PHYSICALDRIVE','') }
        if ($ssdIndexes -contains $systemDiskIndex) { $isSSD = $true }
    } catch {
        Write-Warning "Fallback disk type detection failed: $_"
    }
}

if ($isSSD) {
    Write-Host "SSD detected. Disabling SysMain..."
    Stop-Service  -Name "SysMain" -Force                -ErrorAction SilentlyContinue
    Set-Service   -Name "SysMain" -StartupType Disabled -ErrorAction SilentlyContinue
    Write-Host "SysMain disabled."
} else {
    Write-Host "Not SSD (or type unknown) - SysMain left enabled."
}
