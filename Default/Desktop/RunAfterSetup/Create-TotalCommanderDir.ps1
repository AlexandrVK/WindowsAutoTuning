# Создать каталог Total Commander с полными правами для группы «Пользователи» (BUILTIN\Users)
# Create Total Commander directory with Full Control for BUILTIN\Users (SID S-1-5-32-545)
#
# УРОВЕНЬ 3 / LEVEL 3 — Прямая команда скриптом (права просматриваются и меняются в GUI):
#   RU: Проводник -> C:\Program Files (x86)\Total Commander (на x64) или C:\Program Files\Total Commander (на x86)
#       -> ПКМ по папке -> Свойства -> вкладка «Безопасность» -> Изменить -> Пользователи: Полный доступ
#   EN: File Explorer -> C:\Program Files (x86)\Total Commander (x64) or C:\Program Files\Total Commander (x86)
#       -> Right-click folder -> Properties -> Security tab -> Edit -> Users: Full control
#
# Что изменено / What changed:
#   До / Before:    Каталог отсутствует (только права Администратора на Program Files)
#   После / After:  Каталог создан, BUILTIN\Users (S-1-5-32-545) выданы права FullControl с наследованием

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
