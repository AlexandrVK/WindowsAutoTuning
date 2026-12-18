# Отключить службу SysMain (Superfetch) — только если системный диск является SSD
# Disable SysMain (Superfetch) service — only when the system drive is an SSD
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: Win+R -> services.msc -> «SysMain» -> двойной клик -> Тип запуска: Отключена -> Остановить -> OK
#   EN: Win+R -> services.msc -> "SysMain" -> double-click -> Startup type: Disabled -> Stop -> OK
#
# Что изменено / What changed:
#   До / Before:    SysMain = Автоматически (Automatic), работает
#   После / After:  На SSD: SysMain = Отключена (Disabled), остановлена. На HDD / неизвестном типе — без изменений.

$sysDrive = $env:SystemDrive.TrimEnd(':')
$disk = $null

try {
    $partition = Get-Partition -DriveLetter $sysDrive -ErrorAction Stop
    $disk = Get-PhysicalDisk | Where-Object {
        $_.DeviceId -eq "$($partition.DiskNumber)"
    } | Select-Object -First 1
} catch {
    Write-Warning "Get-Partition/Get-PhysicalDisk failed: $_"
}

$isSSD = $false

if ($disk) {
    Write-Host "System disk: $($disk.FriendlyName), MediaType: $($disk.MediaType)"
    if ($disk.MediaType -eq "SSD" -or $disk.MediaType -eq 4) { $isSSD = $true }
} else {
    try {
        $systemDiskIndex = (Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='${sysDrive}:'" |
            Get-CimAssociatedInstance -ResultClassName Win32_DiskPartition |
            Get-CimAssociatedInstance -ResultClassName Win32_DiskDrive |
            Select-Object -First 1).Index

        $ssdDisks = @(Get-CimInstance -Namespace root\microsoft\windows\storage `
            -ClassName MSFT_PhysicalDisk |
            Where-Object { $_.MediaType -eq 4 })

        $ssdIndexes = @()
        foreach ($d in $ssdDisks) {
            if ($null -ne $d.DeviceId -and "$($d.DeviceId)" -match '(\d+)$') {
                $ssdIndexes += [int]$Matches[1]
            }
        }

        if ($null -ne $systemDiskIndex -and ($ssdIndexes -contains [int]$systemDiskIndex)) {
            $isSSD = $true
        }
    } catch {
        Write-Warning "Fallback disk type detection failed: $_"
    }
}

if ($isSSD) {
    Write-Host "SSD detected. Disabling SysMain..."
    Stop-Service -Name "SysMain" -Force                -ErrorAction SilentlyContinue
    Set-Service  -Name "SysMain" -StartupType Disabled -ErrorAction SilentlyContinue
    Write-Host "SysMain disabled."
} else {
    Write-Host "Not SSD (or type unknown) - SysMain left enabled."
}
