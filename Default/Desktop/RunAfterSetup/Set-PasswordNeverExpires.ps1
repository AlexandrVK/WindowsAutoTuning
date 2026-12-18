# Установить бессрочный пароль для локальных пользователей, отключить требование смены и разрешить пустой пароль
# Set Password Never Expires for local users, disable mandatory change, and allow blank passwords
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (локальные учётные записи, на Pro/Enterprise; в Home оснастка lusrmgr.msc отсутствует):
#   RU: Win+R -> compmgmt.msc -> Служебные программы -> Локальные пользователи и группы -> Пользователи
#       -> ПКМ на пользователе -> Свойства:
#          [ ] Потребовать смену пароля при следующем входе в систему
#          [x] Срок действия пароля не ограничен
#   EN: Win+R -> compmgmt.msc -> System Tools -> Local Users and Groups -> Users
#       -> Right-click user -> Properties:
#          [ ] User must change password at next logon
#          [x] Password never expires
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная политика безопасности (secpol.msc — реально отражается и переключается в secpol.msc):
#   RU: Win+R -> secpol.msc -> Политики учётных записей -> Политика паролей:
#       - «Максимальный срок действия пароля» -> 0 (без ограничения)
#       - «Минимальная длина пароля»          -> 0 символов
#       Локальные политики -> Параметры безопасности:
#       - «Учётные записи: разрешить использование пустых паролей только при консольном входе» -> Отключён
#   EN: Win+R -> secpol.msc -> Account Policies -> Password Policy:
#       - "Maximum password age"              -> 0 (unlimited)
#       - "Minimum password length"           -> 0 characters
#       Local Policies -> Security Options:
#       - "Accounts: Limit local account use of blank passwords to console logon only" -> Disabled
#
# Что изменено / What changed:
#   До / Before:    maxpwage=42, LimitBlankPasswordUse=1 (пустой пароль только локально)
#   После / After:  PasswordNeverExpires=True, MustChangePassword=False (только PrincipalSource=Local),
#                   maxpwage=unlimited, minpwlen=0, LimitBlankPasswordUse=0 (пустой пароль локально и по сети)

Get-LocalUser | Where-Object { $_.Enabled -and $_.PrincipalSource -eq 'Local' } | ForEach-Object {
    $name = $_.Name
    try {
        # Срок действия пароля не ограничен
        Set-LocalUser -Name $name -PasswordNeverExpires $true -ErrorAction Stop
        Write-Host "PasswordNeverExpires = True  : $name"
    } catch {
        Write-Warning "Set-LocalUser failed for '$name': $_"
    }

    # Отключить принудительную смену пароля при следующем входе
    # (Set-LocalUser не имеет параметра для этого — используем net user)
    net user $name /logonpasswordchg:no 2>&1 | Out-Null
    Write-Host "MustChangePassword   = False : $name"
}

# Глобальная политика: без ограничения срока действия и минимальная длина 0 (разрешить пустой пароль)
net accounts /maxpwage:unlimited 2>&1 | Out-Null
net accounts /minpwlen:0         2>&1 | Out-Null
Write-Host "Applied: net accounts /maxpwage:unlimited and /minpwlen:0."

# Разрешить использование пустых паролей при сетевом входе (SMB / RDP)
$lsaPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
if (-not (Test-Path $lsaPath)) { New-Item -Path $lsaPath -Force | Out-Null }
Set-ItemProperty -Path $lsaPath -Name "LimitBlankPasswordUse" -Type DWord -Value 0
Write-Host "Applied: LimitBlankPasswordUse = 0 (blank passwords allowed over network)."
