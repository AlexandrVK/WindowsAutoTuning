# ==============================================================================
# LocalGpo.ps1 — Библиотека работы с Локальной групповой политикой (gpedit.msc)
# LocalGpo.ps1 — Local Group Policy (gpedit.msc) Registry.pol helper library
# ==============================================================================
#
# Назначение (RU):
#   Записывает и удаляет параметры политик Уровня 2 напрямую в бинарные файлы
#   C:\Windows\System32\GroupPolicy\Machine\Registry.pol (Конфигурация компьютера)
#   C:\Windows\System32\GroupPolicy\User\Registry.pol    (Конфигурация пользователя)
#   с обновлением C:\Windows\System32\GroupPolicy\gpt.ini и синхронизацией живого реестра.
#   Благодаря этому на Windows Pro/Enterprise все политики РЕАЛЬНО отображаются
#   в gpedit.msc как «Включено»/«Отключено», и пользователь может переключить их сам.
#   На Windows Home (где gpedit.msc отсутствует) автоматически используется запись в реестр.
#
# Purpose (EN):
#   Reads/writes Level 2 policy entries directly into Windows Registry.pol files
#   (Machine & User) and updates gpt.ini + live registry so policies are genuinely
#   reflected and toggleable inside gpedit.msc on Windows Pro/Enterprise, with
#   automatic live-registry fallback on Windows Home.
#
# Не запускается напрямую инжектором (находится в папке Manual\).
# Подключается через dot-sourcing из скриптов Уровня 2 и их Undo-версий.
# ==============================================================================

$script:PREG_SIG = [byte[]]@(0x50, 0x52, 0x65, 0x67, 0x01, 0x00, 0x00, 0x00) # "PReg" + uint32(1)

function Read-PolEntries {
    param([Parameter(Mandatory)][string]$PolPath)

    $entries = New-Object System.Collections.Generic.List[object]
    if (-not (Test-Path -LiteralPath $PolPath)) { return ,$entries }

    $bytes = [IO.File]::ReadAllBytes($PolPath)
    if ($bytes.Length -lt 8) { return ,$entries }

    # Verify "PReg" header (version 1)
    if ($bytes[0] -ne 0x50 -or $bytes[1] -ne 0x52 -or $bytes[2] -ne 0x65 -or $bytes[3] -ne 0x67) {
        throw "Invalid Registry.pol header in $PolPath"
    }

    $pos = 8
    $enc = [Text.Encoding]::Unicode

    while ($pos + 2 -le $bytes.Length) {
        # Expect '[' (0x005B)
        $open = [BitConverter]::ToUInt16($bytes, $pos)
        if ($open -ne 0x005B) { break }
        $pos += 2

        # Read UTF-16LE null-terminated Key
        $keyStart = $pos
        while ($pos + 2 -le $bytes.Length -and [BitConverter]::ToUInt16($bytes, $pos) -ne 0) { $pos += 2 }
        $key = $enc.GetString($bytes, $keyStart, $pos - $keyStart)
        $pos += 2 # skip null
        $pos += 2 # skip ';'

        # Read UTF-16LE null-terminated ValueName
        $valStart = $pos
        while ($pos + 2 -le $bytes.Length -and [BitConverter]::ToUInt16($bytes, $pos) -ne 0) { $pos += 2 }
        $valName = $enc.GetString($bytes, $valStart, $pos - $valStart)
        $pos += 2 # skip null
        $pos += 2 # skip ';'

        # Read Type (uint32) + ';'
        $regType = [BitConverter]::ToUInt32($bytes, $pos)
        $pos += 4
        $pos += 2 # skip ';'

        # Read Size (uint32) + ';'
        $size = [BitConverter]::ToUInt32($bytes, $pos)
        $pos += 4
        $pos += 2 # skip ';'

        # Read Data bytes
        $data = New-Object byte[] $size
        if ($size -gt 0) {
            [Array]::Copy($bytes, $pos, $data, 0, $size)
        }
        $pos += [int]$size

        # Expect ']' (0x005D)
        if ($pos + 2 -le $bytes.Length -and [BitConverter]::ToUInt16($bytes, $pos) -eq 0x005D) {
            $pos += 2
        }

        $entries.Add([PSCustomObject]@{
            Key  = $key
            Name = $valName
            Type = [uint32]$regType
            Data = [byte[]]$data
        })
    }

    return ,$entries
}

function Write-PolEntries {
    param(
        [Parameter(Mandatory)][string]$PolPath,
        [Parameter(Mandatory)][AllowEmptyCollection()]$Entries
    )

    $dir = Split-Path -Path $PolPath -Parent
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $ms = New-Object IO.MemoryStream
    try {
        $ms.Write($script:PREG_SIG, 0, $script:PREG_SIG.Length)
        $enc   = [Text.Encoding]::Unicode
        $bOpen = [byte[]]@(0x5B, 0x00) # '['
        $bSemi = [byte[]]@(0x3B, 0x00) # ';'
        $bClose = [byte[]]@(0x5D, 0x00) # ']'
        $bNull = [byte[]]@(0x00, 0x00)

        foreach ($e in $Entries) {
            $keyBytes  = $enc.GetBytes([string]$e.Key)
            $nameBytes = $enc.GetBytes([string]$e.Name)
            $typeBytes = [BitConverter]::GetBytes([uint32]$e.Type)
            $dataBytes = [byte[]]$e.Data
            $sizeBytes = [BitConverter]::GetBytes([uint32]$dataBytes.Length)

            $ms.Write($bOpen, 0, 2)
            $ms.Write($keyBytes, 0, $keyBytes.Length)
            $ms.Write($bNull, 0, 2)
            $ms.Write($bSemi, 0, 2)
            $ms.Write($nameBytes, 0, $nameBytes.Length)
            $ms.Write($bNull, 0, 2)
            $ms.Write($bSemi, 0, 2)
            $ms.Write($typeBytes, 0, 4)
            $ms.Write($bSemi, 0, 2)
            $ms.Write($sizeBytes, 0, 4)
            $ms.Write($bSemi, 0, 2)
            if ($dataBytes.Length -gt 0) {
                $ms.Write($dataBytes, 0, $dataBytes.Length)
            }
            $ms.Write($bClose, 0, 2)
        }

        $tmpPath = "$PolPath.tmp"
        [IO.File]::WriteAllBytes($tmpPath, $ms.ToArray())
        Move-Item -LiteralPath $tmpPath -Destination $PolPath -Force
    } finally {
        $ms.Dispose()
    }
}

function Update-LocalGptIni {
    param(
        [Parameter(Mandatory)][ValidateSet('Machine','User')][string]$Scope
    )

    $gpDir  = Join-Path $env:SystemRoot "System32\GroupPolicy"
    $gptIni = Join-Path $gpDir "gpt.ini"

    if (-not (Test-Path -LiteralPath $gpDir)) {
        New-Item -ItemType Directory -Path $gpDir -Force | Out-Null
    }
    # Ensure Machine and User folders exist (gpedit expects both)
    foreach ($sub in @('Machine','User')) {
        $subPath = Join-Path $gpDir $sub
        if (-not (Test-Path -LiteralPath $subPath)) {
            New-Item -ItemType Directory -Path $subPath -Force | Out-Null
        }
    }

    $lines = if (Test-Path -LiteralPath $gptIni) {
        [IO.File]::ReadAllLines($gptIni)
    } else {
        @('[General]', 'Version=0')
    }

    $version = [uint32]0
    $machExt = $null
    $userExt = $null
    $otherLines = New-Object System.Collections.Generic.List[string]

    foreach ($line in $lines) {
        if ($line -match '^\s*Version\s*=\s*(\d+)\s*$') {
            $version = [uint32]$Matches[1]
        } elseif ($line -match '^\s*gPCMachineExtensionNames\s*=\s*(.*)$') {
            $machExt = $Matches[1].Trim()
        } elseif ($line -match '^\s*gPCUserExtensionNames\s*=\s*(.*)$') {
            $userExt = $Matches[1].Trim()
        } elseif ($line -notmatch '^\s*\[General\]\s*$' -and $line.Trim() -ne '') {
            $otherLines.Add($line)
        }
    }

    $regCse   = '{35378EAC-683F-11D2-A89A-00C04FBBCFA2}'
    $machTool = '{D02B1F72-3407-48AE-BA88-E8213C6761F1}'
    $userTool = '{D02B1F73-3407-48AE-BA88-E8213C6761F1}'

    if ($Scope -eq 'Machine') {
        $low  = ($version -band 0xFFFF) + 1
        $high = ($version -band 0xFFFF0000)
        $version = [uint32]($high -bor ($low -band 0xFFFF))

        if ([string]::IsNullOrWhiteSpace($machExt)) {
            $machExt = "[$regCse$machTool]"
        } elseif ($machExt -notmatch [regex]::Escape($regCse)) {
            $machExt = "[$regCse$machTool]$machExt"
        } elseif ($machExt -notmatch [regex]::Escape($machTool)) {
            $machExt = $machExt -replace ([regex]::Escape($regCse)), "$regCse$machTool"
        }
    } else {
        $low  = ($version -band 0xFFFF)
        $high = (($version -shr 16) + 1) -band 0xFFFF
        $version = [uint32](($high -shl 16) -bor $low)

        if ([string]::IsNullOrWhiteSpace($userExt)) {
            $userExt = "[$regCse$userTool]"
        } elseif ($userExt -notmatch [regex]::Escape($regCse)) {
            $userExt = "[$regCse$userTool]$userExt"
        } elseif ($userExt -notmatch [regex]::Escape($userTool)) {
            $userExt = $userExt -replace ([regex]::Escape($regCse)), "$regCse$userTool"
        }
    }

    $out = New-Object System.Collections.Generic.List[string]
    $out.Add('[General]')
    if ($machExt) { $out.Add("gPCMachineExtensionNames=$machExt") }
    $out.Add("Version=$version")
    if ($userExt) { $out.Add("gPCUserExtensionNames=$userExt") }
    foreach ($ol in $otherLines) { $out.Add($ol) }

    [IO.File]::WriteAllText($gptIni, ($out -join "`r`n") + "`r`n", [Text.Encoding]::ASCII)
}

function Set-LocalGpoValue {
    <#
    .SYNOPSIS
      Sets a policy value in both live registry and Local Group Policy (Registry.pol + gpt.ini)
      so it takes effect immediately and is visible/toggleable in gpedit.msc.
    #>
    param(
        [Parameter(Mandatory)][ValidateSet('Machine','User')][string]$Scope,
        [Parameter(Mandatory)][string]$Key,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][ValidateSet('DWord','String','ExpandString')][string]$Type,
        [Parameter(Mandatory)]$Value
    )

    $cleanKey = $Key.TrimStart('\')
    $hive = if ($Scope -eq 'Machine') { 'HKLM:' } else { 'HKCU:' }
    $regPath = "$hive\$cleanKey"

    # 1. Apply to live registry immediately (also ensures Windows Home compatibility)
    if (-not (Test-Path -LiteralPath $regPath)) {
        New-Item -Path $regPath -Force | Out-Null
    }
    Set-ItemProperty -Path $regPath -Name $Name -Type $Type -Value $Value

    # 2. Write into Registry.pol + gpt.ini when Local Group Policy is available (Pro/Enterprise)
    $gpeditPath = Join-Path $env:SystemRoot "System32\gpedit.msc"
    if (-not (Test-Path -LiteralPath $gpeditPath)) {
        return
    }

    $polPath = Join-Path $env:SystemRoot "System32\GroupPolicy\$Scope\Registry.pol"
    $entries = Read-PolEntries -PolPath $polPath

    # Remove existing entry for same Key+Name (and any **del.<Name> marker)
    $delName = "**del.$Name"
    for ($i = $entries.Count - 1; $i -ge 0; $i--) {
        if ($entries[$i].Key -ieq $cleanKey -and ($entries[$i].Name -ieq $Name -or $entries[$i].Name -ieq $delName)) {
            $entries.RemoveAt($i)
        }
    }

    switch ($Type) {
        'DWord' {
            $regTypeCode = [uint32]4
            $dataBytes   = [BitConverter]::GetBytes([uint32]$Value)
        }
        'String' {
            $regTypeCode = [uint32]1
            $dataBytes   = [Text.Encoding]::Unicode.GetBytes(([string]$Value) + "`0")
        }
        'ExpandString' {
            $regTypeCode = [uint32]2
            $dataBytes   = [Text.Encoding]::Unicode.GetBytes(([string]$Value) + "`0")
        }
    }

    $entries.Add([PSCustomObject]@{
        Key  = $cleanKey
        Name = $Name
        Type = $regTypeCode
        Data = [byte[]]$dataBytes
    })

    Write-PolEntries -PolPath $polPath -Entries $entries
    Update-LocalGptIni -Scope $Scope
}

function Remove-LocalGpoValue {
    <#
    .SYNOPSIS
      Removes a policy value from both live registry and Local Group Policy (Registry.pol + gpt.ini)
      so it returns cleanly to "Not Configured" ("Не задано") in gpedit.msc.
    #>
    param(
        [Parameter(Mandatory)][ValidateSet('Machine','User')][string]$Scope,
        [Parameter(Mandatory)][string]$Key,
        [Parameter(Mandatory)][string]$Name
    )

    $cleanKey = $Key.TrimStart('\')
    $hive = if ($Scope -eq 'Machine') { 'HKLM:' } else { 'HKCU:' }
    $regPath = "$hive\$cleanKey"

    # 1. Remove from live registry
    if (Test-Path -LiteralPath $regPath) {
        Remove-ItemProperty -Path $regPath -Name $Name -ErrorAction SilentlyContinue
    }

    # 2. Remove from Registry.pol + bump gpt.ini
    $polPath = Join-Path $env:SystemRoot "System32\GroupPolicy\$Scope\Registry.pol"
    if (-not (Test-Path -LiteralPath $polPath)) {
        return
    }

    $entries = Read-PolEntries -PolPath $polPath
    $removed = $false
    $delName = "**del.$Name"
    for ($i = $entries.Count - 1; $i -ge 0; $i--) {
        if ($entries[$i].Key -ieq $cleanKey -and ($entries[$i].Name -ieq $Name -or $entries[$i].Name -ieq $delName)) {
            $entries.RemoveAt($i)
            $removed = $true
        }
    }

    if ($removed) {
        Write-PolEntries -PolPath $polPath -Entries $entries
        Update-LocalGptIni -Scope $Scope
    }
}
