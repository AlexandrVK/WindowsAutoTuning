# Создание каталога Total Commander с полными правами для пользователей
# 64-bit Windows: C:\Program Files (x86)\Total Commander\
# 32-bit Windows: C:\Program Files\Total Commander\

$is64bit = [Environment]::Is64BitOperatingSystem
$tcPath  = if ($is64bit) { "C:\Program Files (x86)\Total Commander" } `
                         else { "C:\Program Files\Total Commander" }

if (-not (Test-Path $tcPath)) {
    New-Item -ItemType Directory -Path $tcPath -Force | Out-Null
    Write-Host "Directory created: $tcPath"
} else {
    Write-Host "Directory already exists: $tcPath"
}

$acl       = Get-Acl -Path $tcPath
$sid       = [System.Security.Principal.SecurityIdentifier]"S-1-5-32-545"
$identity  = $sid.Translate([System.Security.Principal.NTAccount])
$rights    = [System.Security.AccessControl.FileSystemRights]::FullControl
$inherit   = [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit"
$propagate = [System.Security.AccessControl.PropagationFlags]::None
$type      = [System.Security.AccessControl.AccessControlType]::Allow
$rule      = New-Object System.Security.AccessControl.FileSystemAccessRule(
    $identity, $rights, $inherit, $propagate, $type)
$acl.SetAccessRule($rule)
Set-Acl -Path $tcPath -AclObject $acl

Write-Host "Full Control granted to '$identity' on: $tcPath"
