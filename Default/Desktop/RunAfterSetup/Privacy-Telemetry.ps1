# Отключить телеметрию, программу улучшения качества (CEIP), запросы отзывов и задачи сбора данных
# Disable Windows telemetry, CEIP, feedback prompts, and diagnostic scheduled tasks
#
# УРОВЕНЬ 2 / LEVEL 2 — Локальная групповая политика (gpedit.msc, записывается в Machine\Registry.pol):
#   RU: Win+R -> gpedit.msc -> Конфигурация компьютера -> Административные шаблоны
#       1) Компоненты Windows -> Сбор данных и предварительные сборки:
#          - «Разрешить сбор диагностических данных» (Разрешить телеметрию) -> Включено, значение: 0 (Отключено/Безопасность)
#          - «Не показывать уведомления об отзывах»                         -> Включено
#       2) Система -> Управление связью через Интернет -> Параметры связи через Интернет:
#          - «Отключить программу улучшения качества ПО Windows»            -> Включено
#   EN: Win+R -> gpedit.msc -> Computer Configuration -> Administrative Templates
#       1) Windows Components -> Data Collection and Preview Builds:
#          - "Allow Diagnostic Data" (Allow Telemetry)                      -> Enabled, value: 0 (Diagnostic data off / Security)
#          - "Do not show feedback notifications"                           -> Enabled
#       2) System -> Internet Communication Management -> Internet Communication settings:
#          - "Turn off Windows Customer Experience Improvement Program"     -> Enabled
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (службы, планировщик, частота отзывов — полностью обратимы в GUI):
#   RU: - Параметры (Win+I) -> Конфиденциальность -> Диагностика и отзывы -> Частота отзывов: Никогда
#       - Win+R -> services.msc -> DiagTrack («Функциональные возможности для подключённых пользователей и телеметрия»)
#         и dmwappushservice («Служба маршрутизации push-сообщений WAP...») -> Отключена -> Остановить
#       - Win+R -> taskschd.msc -> Библиотека планировщика -> Microsoft -> Windows:
#         Application Experience (Microsoft Compatibility Appraiser, ProgramDataUpdater, StartupAppTask) и
#         Customer Experience Improvement Program (Consolidator, UsbCeip) -> Отключить
#   EN: - Settings (Win+I) -> Privacy (& security) -> Diagnostics & feedback -> Feedback frequency: Never
#       - Win+R -> services.msc -> "Connected User Experiences and Telemetry" (DiagTrack) &
#         "Device Management Wireless Application Protocol (WAP) Push message Routing Service" (dmwappushservice) -> Disabled -> Stop
#       - Win+R -> taskschd.msc -> Task Scheduler Library -> Microsoft -> Windows ->
#         Application Experience & Customer Experience Improvement Program -> Disable

$helper = Join-Path $PSScriptRoot "Manual\LocalGpo.ps1"
if (Test-Path $helper) { . $helper }

# --- Политики (Уровень 2, видны в gpedit.msc) ---
$dcPolicy   = "SOFTWARE\Policies\Microsoft\Windows\DataCollection"
$ceipPolicy = "SOFTWARE\Policies\Microsoft\SQMClient\Windows"

if (Get-Command Set-LocalGpoValue -ErrorAction SilentlyContinue) {
    Set-LocalGpoValue -Scope Machine -Key $dcPolicy   -Name "AllowTelemetry"                 -Type DWord -Value 0
    Set-LocalGpoValue -Scope Machine -Key $dcPolicy   -Name "DoNotShowFeedbackNotifications" -Type DWord -Value 1
    Set-LocalGpoValue -Scope Machine -Key $ceipPolicy -Name "CEIPEnable"                     -Type DWord -Value 0
    Write-Host "Telemetry policies written to Local Group Policy (visible in gpedit.msc)."
} else {
    foreach ($p in @("HKLM:\$dcPolicy", "HKLM:\$ceipPolicy")) {
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    }
    Set-ItemProperty -Path "HKLM:\$dcPolicy"   -Name "AllowTelemetry"                 -Type DWord -Value 0
    Set-ItemProperty -Path "HKLM:\$dcPolicy"   -Name "DoNotShowFeedbackNotifications" -Type DWord -Value 1
    Set-ItemProperty -Path "HKLM:\$ceipPolicy" -Name "CEIPEnable"                     -Type DWord -Value 0
    Write-Warning "Manual\LocalGpo.ps1 not found - policies applied to live registry only."
}

# Локальная ветка конфигурации (для согласованности с Windows Home)
$dcCfg = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection"
if (-not (Test-Path $dcCfg)) { New-Item -Path $dcCfg -Force | Out-Null }
Set-ItemProperty -Path $dcCfg -Name "AllowTelemetry" -Type DWord -Value 0

# --- GUI (Уровень 1): SIUF — частота запросов обратной связи = Никогда ---
$siuf = "HKCU:\Software\Microsoft\Siuf\Rules"
if (-not (Test-Path $siuf)) { New-Item -Path $siuf -Force | Out-Null }
Set-ItemProperty -Path $siuf -Name "NumberOfSIUFInPeriod" -Type DWord -Value 0
Set-ItemProperty -Path $siuf -Name "PeriodInNanoSeconds"  -Type DWord -Value 0

# --- GUI (Уровень 1): Службы ---
foreach ($svc in @('DiagTrack', 'dmwappushservice')) {
    $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
    if ($s) {
        Stop-Service -Name $svc -Force                -ErrorAction SilentlyContinue
        Set-Service  -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
        Write-Host "Service disabled: $svc"
    }
}

# --- GUI (Уровень 1): Задачи планировщика ---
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
    Disable-ScheduledTask -TaskPath $path -TaskName $name -ErrorAction SilentlyContinue | Out-Null
    Write-Host "Task disabled: $name"
}

Write-Host "Telemetry disabled. Reboot recommended."
