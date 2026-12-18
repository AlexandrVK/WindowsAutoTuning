# Восстановить телеметрию, службы, задачи планировщика и вернуть политики в «Не задано»
# Restore Windows telemetry, services, scheduled tasks, and reset policies to "Not Configured"
#
# УРОВЕНЬ 2 / LEVEL 2 — gpedit.msc: Data Collection / CEIP -> Не задано (Not Configured)
# УРОВЕНЬ 1 / LEVEL 1 — GUI: services.msc (DiagTrack=Automatic, dmwappushservice=Manual), taskschd.msc

$helper = Join-Path (Split-Path $PSScriptRoot -Parent) "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

$dcPolicy   = "SOFTWARE\Policies\Microsoft\Windows\DataCollection"
$ceipPolicy = "SOFTWARE\Policies\Microsoft\SQMClient\Windows"

if (Get-Command Remove-LocalGpoValue -ErrorAction SilentlyContinue) {
    Remove-LocalGpoValue -Scope Machine -Key $dcPolicy   -Name "AllowTelemetry"
    Remove-LocalGpoValue -Scope Machine -Key $dcPolicy   -Name "DoNotShowFeedbackNotifications"
    Remove-LocalGpoValue -Scope Machine -Key $ceipPolicy -Name "CEIPEnable"
    Write-Host "Telemetry policies reset to Not Configured in gpedit.msc."
} else {
    Remove-ItemProperty -Path "HKLM:\$dcPolicy"   -Name "AllowTelemetry"                 -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\$dcPolicy"   -Name "DoNotShowFeedbackNotifications" -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path "HKLM:\$ceipPolicy" -Name "CEIPEnable"                     -ErrorAction SilentlyContinue
}

$cfgPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"
if (Test-Path $cfgPath) {
    Set-ItemProperty -Path $cfgPath -Name "AllowTelemetry" -Type DWord -Value 1 -ErrorAction SilentlyContinue
}

# --- SIUF ---
Remove-Item -Path "HKCU:\Software\Microsoft\Siuf\Rules" -Recurse -Force -ErrorAction SilentlyContinue

# --- Службы ---
$svcDefaults = @{
    'DiagTrack'        = 'Automatic'
    'dmwappushservice' = 'Manual'
}
foreach ($svc in $svcDefaults.Keys) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        Set-Service -Name $svc -StartupType $svcDefaults[$svc] -ErrorAction SilentlyContinue
        if ($svcDefaults[$svc] -eq 'Automatic') {
            Start-Service -Name $svc -ErrorAction SilentlyContinue
        }
        Write-Host "Service restored ($($svcDefaults[$svc])): $svc"
    }
}

# --- Задачи планировщика ---
$tasks = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Application Experience\StartupAppTask",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
)
foreach ($task in $tasks) {
    $path = $task.Substring(0, $task.LastIndexOf('\') + 1)
    $name = $task.Split('\')[-1]
    Enable-ScheduledTask -TaskPath $path -TaskName $name -ErrorAction SilentlyContinue | Out-Null
    Write-Host "Task restored: $name"
}

Write-Host "Telemetry restored."
