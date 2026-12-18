# Windows 10/11 Post-Install Package — Default

---

## Block 1 — Overview, Installation & Setup

### What this is

A collection of registry files and PowerShell scripts that automatically configure a fresh Windows installation. Settings cover privacy, performance, UI tweaks, keyboard layouts, network, and convenience tools. The package runs once on first user login and then hides itself.

Compatible with **Windows 10** and **Windows 11**. Settings that only apply to one version are applied conditionally and skip silently on the other.

### File priority rule

Every file follows a three-level priority for how the setting can be viewed and changed manually after applying (comments inside every file are documented in both **Russian and English** Windows UI terminology):

- **Level 1 — GUI** — equivalent to a user action in Windows Settings (Win+I), Control Panel, or `services.msc`, and **fully reversible in the GUI** (no blocking `Policies` lock).
- **Level 2 — gpedit / secpol** — when no GUI option exists, policies are written directly into Local Group Policy (`C:\Windows\System32\GroupPolicy\Machine|User\Registry.pol` and `gpt.ini`) via the built-in helper `Manual\LocalGpo.ps1` (no third-party binaries) and synced to the live registry. Policies genuinely appear as Enabled/Disabled inside `gpedit.msc` and can be toggled by the user there (Windows Home falls back to the live registry automatically).
- **Level 3 — Registry / direct command** — no GUI or policy equivalent exists. The registry path/action and before/after values are documented in the file's comments.

When writing new files: always try Level 1 first, then Level 2 (via `Manual\LocalGpo.ps1`), then Level 3 as a last resort.

### How the injector works

`injector.cmd` is placed in `Default\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\`. When Windows creates a new user profile it copies the `Default` folder contents there, so the injector runs automatically on first login.

On launch it requests UAC elevation if not already running as Administrator, then processes the `RunAfterSetup` folder in this order:

```
1. .bat / .cmd files  (except injector.cmd and Run-Manual.cmd)
2. .reg files         (imported via reg import)
3. .ps1 files         (powershell -NoProfile -ExecutionPolicy Bypass)
```

After all files are processed:
- The `RunAfterSetup` folder is **hidden** (`attrib +h`) — disappears from the desktop visually but remains accessible via Explorer with "Show hidden files" enabled, or directly by path.
- The injector deletes itself.
- A log is written to `%TEMP%\RunAfterSetup.log`.

The `Undo\` subfolder is **never touched** by the injector. Run files from it manually to revert individual settings.

### Manual re-run (`Manual\Run-Manual.cmd`)

To manually re-apply all scripts from `RunAfterSetup\` without deleting the script or hiding the folder, run `Desktop\RunAfterSetup\Manual\Run-Manual.cmd`:
- Prompts `Continue? (Y/N)` once at startup (prevents accidental launch; passed across UAC via `/confirmed` so it is not asked twice).
- Prevents duplicate runs via a PID-validated lock file `%TEMP%\RunManual.lock` (auto-recovers if the window was closed forcibly).
- Writes a log to `%TEMP%\RunManual.log`.

### Deployment on a USB flash drive

To have the package apply automatically during Windows installation:

1. Prepare a bootable Windows 10/11 USB flash drive (Rufus or Windows Media Creation Tool).
2. On the flash drive create the folder path:
   ```
   sources\$OEM$\$1\Users\
   ```
3. Copy the entire `Default\` folder into `Users\`:
   ```
   sources\$OEM$\$1\Users\Default\
   ```
4. During installation Windows Setup automatically copies `Default\` contents into the new user profile template.
5. On first login `injector.cmd` runs from Startup and applies all settings.

The `$OEM$` structure is a standard Windows OEM customization mechanism — no third-party tools required.

### Adding your own scripts

Drop any `.bat`, `.cmd`, `.reg`, or `.ps1` file into `Desktop\RunAfterSetup\` — the injector picks it up automatically.

- Place a corresponding rollback file with the same name in `Undo\`.
- Follow the three-level priority rule.
- Include a comment block describing what the setting does, which level it is, how to find it manually, and the before/after values.

---

## Block 2 — Project Structure

```
Default\
│
├── AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\
│   └── injector.cmd                    Runs on first login, applies everything
│
└── Desktop\RunAfterSetup\
    │
    ├── readme.txt
    │
    ├── — Keyboard ────────────────────────────────────────────────────
    ├── Keyboard-Layouts.ps1                              [L1]
    ├── Keyboard-Toggle.reg                               [L1]
    │
    ├── — Explorer / Desktop ──────────────────────────────────────────
    ├── Explorer-ShortcutSuffix.reg                       [L3]
    ├── Explorer-DesktopIcons.reg                         [L1]
    ├── Explorer-OpenWithNotepad.reg                      [L3]
    ├── Explorer-RegisterDLL.reg                          [L3]
    │
    ├── — Context Menu (Tools submenu) ────────────────────────────────
    ├── Explorer-ContextMenu-ComputerMgmt.reg     [L3]   #1
    ├── Explorer-ContextMenu-ControlPanel.reg     [L3]   #2
    ├── Explorer-ContextMenu-TaskMgr.reg          [L3]   #3
    ├── Explorer-ContextMenu-Regedit.reg          [L3]   #4
    ├── Explorer-ContextMenu-Programs.reg         [L3]   #5
    ├── Explorer-ContextMenu-System.reg           [L3]   #6
    ├── Explorer-ContextMenu-PowerShellAdmin.reg  [L3]   #7
    ├── Explorer-ContextMenu-CmdAdmin.reg         [L3]   #8
    ├── Explorer-ContextMenu-ReloadRegistry.reg   [L3]   #9
    │
    ├── — Internet / Security ─────────────────────────────────────────
    ├── Internet-Warnings.reg                             [L1]
    ├── Internet-LowRiskFiles.ps1                         [L2]  gpedit.msc
    │
    ├── — Policies ────────────────────────────────────────────────────
    ├── Policies-DisableLock.ps1                          [L2]  gpedit.msc
    ├── Policies-NoHardwareTab.reg                        [L1]
    │
    ├── — Privacy ─────────────────────────────────────────────────────
    ├── Privacy-Telemetry.ps1                             [L2/L1] gpedit.msc + services/tasks
    ├── Privacy-ActivityHistory.ps1                       [L2]  gpedit.msc
    ├── Privacy-TailoredExperiences.reg                   [L1]
    ├── Privacy-StartMenuAds.reg                          [L1/L3]
    ├── Disable-Cortana.ps1                               [L2]  gpedit.msc
    │
    ├── — System ──────────────────────────────────────────────────────
    ├── System-WebDav.reg                                 [L3]
    │
    ├── — Scripts ─────────────────────────────────────────────────────
    ├── Set-UkraineTimezone.bat                           [L1]
    ├── Disable-W11Upgrade.ps1                            [L2]  Windows 10 only (gpedit.msc)
    ├── Disable-DeliveryOptimization.ps1                  [L1]
    ├── Disable-NewsAndInterests.ps1                      [L1/L2] Win 11 GUI / Win 10 gpedit.msc
    ├── Disable-SysMain.ps1                               [L1]  SSD only
    ├── Disable-UnusedServices.ps1                        [L1]  MapsBroker, Fax
    ├── Disable-WindowsDefender.ps1                       [L1]
    ├── Disable-WindowsSearch.ps1                         [L1]
    ├── Enable-NetworkDiscoveryAndSharing.ps1             [L1]
    ├── Enable-StorageSense.ps1                           [L1]
    ├── Hide-MeetNowIcon.ps1                              [L2]  Windows 10 only (gpedit.msc)
    ├── Hide-SearchBox.ps1                                [L1]
    ├── Unpin-TaskbarApps.ps1                             [L1]  keep File Explorer only
    ├── Remove-OneDriveStartup.ps1                        [L1]
    ├── Set-HighPerformancePower.ps1                      [L1]  Desktop only
    ├── Set-PasswordNeverExpires.ps1                      [L1/L2]
    ├── Set-W11StartMenuLeft.ps1                          [L1]  Windows 11 only
    ├── Create-TempSymlink.ps1                            [L3]
    ├── Create-TotalCommanderDir.ps1                      [L3]
    │
    ├── Manual\
    │   ├── Run-Manual.cmd                                Manual re-run
    │   └── LocalGpo.ps1                                  Registry.pol helper for gpedit.msc
    │
    └── Undo\                      Manual rollback — NOT run by injector
        ├── (one rollback file per file above)
        ├── Explorer-ContextMenu-Tools-RemoveAll.reg
        └── readme.txt
```

---

## Block 3 — Module Descriptions

### Keyboard-Layouts.ps1
Sets three keyboard input layouts via `Set-WinUserLanguageList`: English US (`en-US`, primary), Russian (`ru-RU`), Ukrainian (`uk-UA`).  
**Level 1**: Settings → Time & Language → Language → Add a language. Order in the list determines switch order.  
Undo: restores `en-US` only.

### Keyboard-Toggle.reg
Sets the keyboard layout switch hotkey to Ctrl+Shift.  
**Level 1**: Settings → Time & Language → Language → Keyboard → Input language hot keys → Switch Input Language: Ctrl+Shift.  
Registry: `HKCU\Keyboard Layout\Toggle` → `Hotkey=2` (1=Alt+Shift default, 2=Ctrl+Shift, 3=none)  
Undo: restores Alt+Shift.

### Explorer-ShortcutSuffix.reg
Removes the "- Shortcut" suffix appended to newly created shortcuts.  
**Level 3**: No GUI or gpedit equivalent.  
Registry: `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer` → `link`  
Default: `hex:1e,00,00,00` → Changed: `hex:00,00,00,00`  
Undo: restores default value.

### Explorer-DesktopIcons.reg
Shows system icons on the desktop: This PC (`{20D04FE0-...}`), Control Panel (`{5399E694-...}`), Network (`{F02C1A0D-...}`).  
**Level 1**: Settings → Personalization → Themes → Desktop icon settings.  
Registry: `HKCU\...\HideDesktopIcons\NewStartPanel` — icon GUIDs set to `dword:0` (show).  
Undo: sets all GUIDs to `dword:1` (hide — Windows 10/11 default).

### Explorer-OpenWithNotepad.reg
Adds "Open with Notepad" to the context menu of any file.  
**Level 3**: No GUI equivalent for adding context menu entries.  
Registry: `HKCR\*\shell\Открыть с помощью Блокнота\command` → `notepad.exe "%1"`  
Undo: removes the key.

### Explorer-RegisterDLL.reg
Adds Register and Unregister to the context menu of `.dll` files, and Register to `.ocx` files (elevated `regsvr32` via UAC).  
**Level 3**: No GUI equivalent.  
Registry: `HKCR\dllfile\Shell`, `HKCR\ocxfile\Shell`  
Undo: removes the added keys.

### Explorer-ContextMenu-\* (Tools submenu)
Nine files, each adding one item to a **Tools** submenu in the desktop and folder background right-click menu (on Windows 11, shown under "Show more options" / `Shift+F10`). Sorted by key prefix:

| # | Item | Action |
|---|------|--------|
| 1 | Computer Management | `mmc.exe compmgmt.msc` |
| 2 | Control Panel | `control.exe` |
| 3 | Task Manager | `taskmgr` |
| 4 | Registry Editor | `regedit` |
| 5 | Programs and Features | `control appwiz.cpl` |
| 6 | System | `control.exe sysdm.cpl` (classic System Properties) |
| 7 | PowerShell (Administrator) | Elevated PowerShell in the current folder (`%V`) |
| 8 | CMD (Administrator) | Elevated CMD in the current folder (`%V`) |
| 9 | Reload Registry | Elevated `gpupdate /force` + `explorer.exe` restart |

**Level 3**: No GUI for adding context menu entries.  
Each Undo file removes only its own subkey. `Explorer-ContextMenu-Tools-RemoveAll.reg` removes the entire Tools submenu at once.

### Internet-Warnings.reg
Disables four Internet Settings warnings: certificate address mismatch, intranet zone transition, Windows authentication (NTLM/Kerberos), and form redirect.  
**Level 1**: Control Panel → Internet Options → Advanced tab → Security section.  
Registry: `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings` — four values set to 0.  
Undo: restores all to 1.

### Internet-LowRiskFiles.ps1
Suppresses the "Open File — Security Warning" for common file types (.exe, .bat, .reg, .msi, .zip etc.) and disables Zone.Identifier marks. Written to `User\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc`).  
**Level 2**: gpedit → User Config → Admin Templates → Windows Components → Attachment Manager.  
Undo: resets both policies to "Not Configured" in `gpedit.msc` and registry.

### Policies-DisableLock.ps1
Disables workstation lock via Win+L and Ctrl+Alt+Del → Lock. Written to `User\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc`).  
**Level 2**: gpedit → User Config → Admin Templates → System → Ctrl+Alt+Del Options → Remove Lock Computer → Enabled.  
Undo: resets the policy to "Not Configured" in `gpedit.msc` and registry.

### Policies-NoHardwareTab.reg
Removes the "Suggest ways to finish setting up your device" (SCOOBE) prompt after login.  
**Level 1**: Settings → System → Notifications (Win 11: Additional settings) → "Suggest ways to get the most out of Windows and finish setting up this device" → Off.  
Registry: `HKCU\...\UserProfileEngagement` → `ScoobeSystemSettingEnabled=0`, `HKCU\...\ContentDeliveryManager` → `SubscribedContent-310093Enabled=0`  
Undo: sets both values to `1`.

### Privacy-Telemetry.ps1
Writes `AllowTelemetry=0`, `DoNotShowFeedbackNotifications=1`, and `CEIPEnable=0` into `Machine\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc`). Disables `DiagTrack` and `dmwappushservice`, SIUF feedback prompts, and 5 CEIP / Application Experience scheduled tasks.  
**Level 2** (`gpedit.msc`) + **Level 1** (`services.msc`, `taskschd.msc`, Settings).  
Undo: resets policies to "Not Configured" in `gpedit.msc`, restores services (`DiagTrack` Automatic, `dmwappushservice` Manual) and all 5 scheduled tasks.

### Privacy-ActivityHistory.ps1
Disables Activity History and Timeline (Win+Tab). Written to `Machine\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc`).  
**Level 2**: gpedit → Computer Config → Admin Templates → System → OS Policies → Enables Activity Feed / Allow publishing / upload of User Activities → Disabled.  
Undo: resets all three policies to "Not Configured" in `gpedit.msc` and registry.

### Privacy-TailoredExperiences.reg
Disables personalized tips, ads, and recommendations based on diagnostic data.  
**Level 1**: Settings → Privacy → Diagnostics & feedback → Tailored experiences → Off.  
Registry: `HKCU\...\Privacy` → `TailoredExperiencesWithDiagnosticDataEnabled=0`  
Undo: sets value to 1.

### Privacy-StartMenuAds.reg
Disables app suggestions in Start, auto-installation of sponsored apps, lock screen ads and rotating content.  
**Level 1** (partial): Settings → System → Notifications → "Get tips, tricks and suggestions" → Off; Settings → Personalization → Lock screen → "Get fun facts, tips..." → Off.  
Keys for silent app installation have no GUI — Level 3.  
Registry: `HKCU\...\ContentDeliveryManager` — 13 keys set to 0.  
Undo: restores all to 1.

### Disable-Cortana.ps1
Disables Cortana and Bing web search in the Start menu search bar (Windows 10 and Windows 11). Written to `Machine\Registry.pol` and `User\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc`).  
**Level 2**: gpedit → Computer Config → Windows Components → Search; User Config → File Explorer (`DisableSearchBoxSuggestions=1`).  
Undo: resets all six policies to "Not Configured" in `gpedit.msc` and registry.

### System-WebDav.reg
Removes the WebDav client file size upload limit.  
**Level 3**: No GUI or gpedit equivalent.  
Registry: `HKLM\SYSTEM\CurrentControlSet\Services\WebClient\Parameters` → `FileSizeLimitInBytes`  
Default: `0x02FAF080` (~50 MB) → Changed: `0xFFFFFFFF` (~4 GB)  
Undo: restores 50 MB.

### Set-UkraineTimezone.bat
Sets the system timezone to FLE Standard Time (Ukraine: UTC+2 winter / UTC+3 summer).  
Command: `tzutil /s "FLE Standard Time"`  
**Level 1**: Settings → Time & Language → Date & time → Time zone → "(UTC+02:00) Helsinki, Kyiv, Riga, Sofia, Tallinn, Vilnius".  
Undo: sets Russian Standard Time (UTC+3).

### Disable-W11Upgrade.ps1
Pins the target Windows 10 release (`22H2`, or current `DisplayVersion` on LTSC), blocking the Windows 11 upgrade offer. **Applied only on Windows 10** — skips automatically on Windows 11 (build ≥ 22000).  
**Level 2**: gpedit (Pro/Enterprise) → Computer Config → Admin Templates → Windows Components → Windows Update → Manage updates offered from Windows Update → Select the target Feature Update version.  
Registry: `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` — `ProductVersion`, `TargetReleaseVersion`, `TargetReleaseVersionInfo`.  
Undo: removes the three policy keys, allowing Windows Update to offer Windows 11 again.

### Disable-DeliveryOptimization.ps1
Sets P2P mode to HTTP only (`DownloadMode=0`) — disables uploading and downloading Windows updates to/from other PCs. Written to the GUI store `HKEY_USERS\S-1-5-20\...\DeliveryOptimization\Settings` and `Config` **without Policies**, so the Settings toggle remains fully interactive and reversible (`DoSvc` is not disabled).  
**Level 1**: Settings → Windows Update → Delivery Optimization → Allow downloads from other PCs → Off.  
Undo: restores `DownloadMode=1` (LAN).

### Disable-NewsAndInterests.ps1
On **Windows 11**, hides the Widgets button via pure **Level 1** (`TaskbarDa=0`, no `Dsh` policy — fully reversible in Settings). On **Windows 10**, disables News and Interests via **Level 2** (`Windows Feeds\EnableFeeds=0` in `Machine\Registry.pol`, visible in `gpedit.msc`) + `HKCU\...\Feeds`.  
Undo: restores `TaskbarDa=1` on Win 11, or resets the policy to "Not Configured" and restores `Feeds` on Win 10.

### Disable-SysMain.ps1
Disables the SysMain (Superfetch) service **only if the system drive is an SSD**. On HDD Superfetch is useful and is left enabled. If disk type cannot be determined the service is left enabled. Detection uses `Get-Partition` + `Get-PhysicalDisk` with a fallback to `MSFT_PhysicalDisk` WMI.  
**Level 1**: services.msc → SysMain → Startup type: Disabled → Stop.  
Undo: re-enables and starts the service.

### Disable-UnusedServices.ps1
Disables unused home-PC services `MapsBroker` (Downloaded Maps Manager) and `Fax`.  
**Level 1**: services.msc → "Downloaded Maps Manager" / "Fax" → Disabled → Stop.  
Undo: restores `MapsBroker` to Automatic (Delayed Start) and `Fax` to Manual.

### Disable-WindowsDefender.ps1
Disables Defender components via `Set-MpPreference` (without engine `Policies`, so all protection toggles in GUI remain interactive). Suppresses all Windows Security warnings/notifications: `Windows.SystemToast.SecurityAndMaintenance` and `Windows.Defender.SecurityCenter` (`HKCU`), `Windows Defender\Reporting`, and `DisableNotifications` / `DisableEnhancedNotifications` in `Machine\Registry.pol` via `Manual\LocalGpo.ps1` (genuinely visible in `gpedit.msc` → Windows Security → Notifications) + restarts `SecurityHealthSystray`.  
**Level 1** (protection toggles) + **Level 2** (`gpedit.msc` for notifications).  
Undo: restores Defender protection, toasts, and resets notification policies to "Not Configured" in `gpedit.msc`.

### Disable-WindowsSearch.ps1
Stops and disables the WSearch service (file indexing). Win+S search still works without an index.  
**Level 1**: services.msc → Windows Search → Startup type: Disabled → Stop.  
Undo: re-enables and starts WSearch.

### Enable-NetworkDiscoveryAndSharing.ps1
Starts and sets to Automatic: `FDResPub`, `SSDPSRV`, `upnphost`, `fdPHost`, `LanmanServer`. Enables firewall rules for Network Discovery and File and Printer Sharing via locale-independent Group IDs (`@FirewallAPI.dll,-28502`, `@FirewallAPI.dll,-32752`).  
**Level 1**: Settings → Network → Advanced sharing settings → Turn on network discovery / Turn on file and printer sharing.  
Undo: sets `FDResPub`, `SSDPSRV`, `upnphost`, `fdPHost` to Manual (`LanmanServer` is untouched) and disables the firewall rules.

### Enable-StorageSense.ps1
Enables Storage Sense: runs every 7 days (`2048=7`), cleans temporary files (`04=1`) and Recycle Bin files older than 14 days (`08=1`, `256=14`).  
**Level 1**: Settings → System → Storage → Storage Sense → turn on; "Configure Storage Sense or run it now" for the schedule.  
Undo: sets the enabled flag `01=0`.

### Hide-MeetNowIcon.ps1
Hides the Meet Now (video call) icon from the system tray on Windows 10 (skipped automatically on Windows 11).  
**Level 2**: gpedit → User Config → Admin Templates → Start Menu and Taskbar → "Remove the Meet Now icon" → Enabled.  
Registry: `HKCU\...\Policies\Explorer` → `HideSCAMeetNow=1`  
Undo: removes the policy value.

### Hide-SearchBox.ps1
Hides the search box from the taskbar. Win+S shortcut still works.  
**Level 1**: Right-click taskbar → Search → Hidden.  
Registry: `HKCU\...\Search` → `SearchboxTaskbarMode=0` (0=hidden, 1=icon, 2=full box)  
Undo: restores value to 2.

### Unpin-TaskbarApps.ps1
Unpins all pinned taskbar icons (Edge, Microsoft Store, Mail, etc.) **except File Explorer**, using the native localized Shell verb (`shell32.dll #5387`, locale-independent, without restarting `explorer.exe`).  
**Level 1**: Right-click any pinned icon on the taskbar → "Unpin from taskbar" (any app can be re-pinned via Start).  
Undo: attempts to re-pin Edge and Microsoft Store (or pin manually via Start).

### Remove-OneDriveStartup.ps1
Stops running `OneDriveSetup` / `OneDrive` processes (prevents first-login race condition), disables `OneDrive` and `OneDriveSetup` in `StartupApproved\Run` (exact Task Manager mechanism), and removes `Startup\OneDrive.lnk` and `OneDriveSetup` from `Run`. OneDrive is not uninstalled.  
**Level 1**: Task Manager → Startup tab → Microsoft OneDrive → Disable.  
Undo: sets Enabled in `StartupApproved\Run` and restores the `HKCU\...\Run` key.

### Set-HighPerformancePower.ps1
Activates the "High Performance" power scheme. **Applied only on desktop PCs / VMs without a battery** — detected via `Win32_SystemEnclosure.ChassisTypes` (3,4,5,6,7,13,15,16,35,36 and 1,2 without battery) + `Win32_Battery`. Restores the scheme via `powercfg /duplicatescheme` if hidden/missing.  
**Level 1**: Control Panel → Power Options → High performance.  
Undo: activates the Balanced scheme (GUID `381b4222-f694-41f0-9685-ff5bb260df2e`).

### Set-PasswordNeverExpires.ps1
Sets `PasswordNeverExpires=True` and `MustChangePassword=False` for all active local accounts (`PrincipalSource = Local`, safe when Microsoft Accounts exist). Applies `net accounts /maxpwage:unlimited`, `net accounts /minpwlen:0`, and `HKLM\SYSTEM\CurrentControlSet\Control\Lsa\LimitBlankPasswordUse=0` (allows blank passwords locally and over the network).  
**Level 1** (Pro/Enterprise): compmgmt.msc → Local Users and Groups → Users → Properties.  
**Level 2**: secpol.msc → Security Options → "Accounts: Limit local account use of blank passwords to console logon only" → Disabled.  
Undo: sets `PasswordNeverExpires=False`, `maxpwage:42`, and `LimitBlankPasswordUse=1`.

### Set-W11StartMenuLeft.ps1
Moves the Start button to the left corner of the taskbar. **Applied only on Windows 11** (build ≥ 22000) — skips silently on Windows 10.  
**Level 1**: Settings → Personalization → Taskbar → Taskbar behaviors → Taskbar alignment: Left.  
Registry: `HKCU\...\Explorer\Advanced` → `TaskbarAl=0` (0=left, 1=center)  
Undo: sets TaskbarAl=1.

### Create-TempSymlink.ps1
Creates a symbolic link `C:\Тemp` (where the T is the Cyrillic letter `U+0422`, visually identical to Latin T) pointing to `%TEMP%` of the current user. Designed intentionally for quick manual access to clean temporary files without conflicting with a real Latin `C:\Temp` folder created by software. Requires Administrator rights. If the link already exists as a symlink it is replaced; if it is a real folder the script exits without changes.  
Undo: removes the symlink only.

### Create-TotalCommanderDir.ps1
Detects OS bitness and creates the Total Commander directory with Full Control for `BUILTIN\Users` (SID `S-1-5-32-545`, locale-independent):
- 64-bit: `C:\Program Files (x86)\Total Commander\`
- 32-bit: `C:\Program Files\Total Commander\`

Undo: removes the directory only if it is empty.
