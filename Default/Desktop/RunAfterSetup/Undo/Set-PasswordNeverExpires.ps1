# Вернуть стандартный срок действия пароля (42 дня) и запрет пустых паролей по сети
# Restore default password expiration (42 days) and console-only blank password policy
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI: compmgmt.msc -> Local Users and Groups -> Users -> Properties
# УРОВЕНЬ 2 / LEVEL 2 — secpol.msc:
#   RU: Политика паролей (42 дня); Параметры безопасности -> LimitBlankPasswordUse -> Включён (1)
#   EN: Password Policy (42 days); Security Options -> "Limit local account use of blank passwords..." -> Enabled (1)

Get-LocalUser | Where-Object { $_.Enabled -and $_.PrincipalSource -eq 'Local' } | ForEach-Object {
    try {
        Set-LocalUser -Name $_.Name -PasswordNeverExpires $false -ErrorAction Stop
        Write-Host "PasswordNeverExpires = False: $($_.Name)"
    } catch {
        Write-Warning "Set-LocalUser failed for '$($_.Name)': $_"
    }
}

net accounts /maxpwage:42 2>&1 | Out-Null
Write-Host "net accounts /maxpwage:42 applied."

$lsaPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
if (Test-Path $lsaPath) {
    Set-ItemProperty -Path $lsaPath -Name "LimitBlankPasswordUse" -Type DWord -Value 1
    Write-Host "LimitBlankPasswordUse restored to 1 (console only)."
}
