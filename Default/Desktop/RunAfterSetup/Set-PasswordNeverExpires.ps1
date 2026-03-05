# Установить бессрочный пароль для всех активных локальных пользователей
# и отключить принудительную смену пароля при следующем входе
#
# УРОВЕНЬ 1 - GUI:
#   Управление компьютером (compmgmt.msc)
#   -> Служебные программы -> Локальные пользователи и группы -> Пользователи
#   -> ПКМ на пользователе -> Свойства
#   Снять флажок: "Потребовать смену пароля при следующем входе в систему"
#   Установить флажок: "Срок действия пароля не ограничен"
#
# Скрипт применяет обе настройки ко всем активным локальным учётным записям.
# После выполнения проверить: compmgmt.msc -> Локальные пользователи и группы

Get-LocalUser | Where-Object { $_.Enabled } | ForEach-Object {
    $name = $_.Name

    # Срок действия пароля не ограничен
    Set-LocalUser -Name $name -PasswordNeverExpires $true
    Write-Host "PasswordNeverExpires = True  : $name"

    # Отключить принудительную смену пароля при следующем входе
    # (Set-LocalUser не имеет параметра для этого — используем net user)
    net user $name /logonpasswordchg:no 2>&1 | Out-Null
    Write-Host "MustChangePassword   = False : $name"
}

# Глобальная политика максимального возраста пароля
net accounts /maxpwage:unlimited 2>&1 | Out-Null
Write-Host "Done. net accounts /maxpwage:unlimited applied."
Write-Host "Check: compmgmt.msc -> Local Users and Groups -> Users"
