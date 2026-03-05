# Вернуть стандартный срок действия пароля (42 дня)
# УРОВЕНЬ 1 - GUI: compmgmt.msc -> Local Users and Groups -> Users -> Properties

Get-LocalUser | Where-Object { $_.Enabled } | ForEach-Object {
    Set-LocalUser -Name $_.Name -PasswordNeverExpires $false
    Write-Host "PasswordNeverExpires = False: $($_.Name)"
}
net accounts /maxpwage:42 2>&1 | Out-Null
Write-Host "net accounts /maxpwage:42 applied."
