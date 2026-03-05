# Windows 10/11 Post-Install Package — Default

---

## Block 1 — Overview, Installation & Setup

### What this is

A collection of registry files and PowerShell scripts that automatically configure a fresh Windows installation. Settings cover privacy, performance, UI tweaks, keyboard layouts, network, and convenience tools. The package runs once on first user login and then hides itself.

Compatible with **Windows 10** and **Windows 11**. Settings that only apply to one version are applied conditionally and skip silently on the other.

### File priority rule

Every file follows a three-level priority for how the setting can be viewed and changed manually after applying:

- **Level 1 — GUI** — available in Windows Settings (Win+I) or Control Panel. The GUI path is documented in the file's comments.
- **Level 2 — gpedit** — managed via Group Policy Editor (`gpedit.msc`). The exact policy path is documented in the file's comments.
- **Level 3 — Registry** — no GUI or gpedit equivalent exists. The registry key path, default value, and changed value are documented in the file's comments.

When writing new files: always try Level 1 first, then Level 2, then Level 3 as a last resort.

### How the injector works

`injector.cmd` is placed in `Default\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup\`. When Windows creates a new user profile it copies the `Default` folder contents there, so the injector runs automatically on first login.

On launch it requests UAC elevation if not already running as Administrator, then processes the `RunAfterSetup` folder in this order:

```
1. .bat / .cmd files  (except injector.cmd itself)
2. .reg files         (imported silently via regedit /s)
3. gpupdate /force
4. .ps1 files         (powershell -NoProfile -ExecutionPolicy Bypass)
```

After all files are processed:
- The `RunAfterSetup` folder is **hidden** (`attrib +h`) — disappears from the desktop visually but remains accessible via Explorer with "Show hidden files" enabled, or directly by path.
- The injector deletes itself.
- A log is written to `%TEMP%\RunAfterSetup.log`.

The `Undo\` subfolder is **never touched** by the injector. Run files from it manually to revert individual settings.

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
    ├── Keyboard-Layouts.reg                              [L1]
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
    ├── Internet-LowRiskFiles.reg                         [L2]
    │
    ├── — Policies ────────────────────────────────────────────────────
    ├── Policies-DisableLock.reg                          [L2]
    ├── Policies-NoHardwareTab.reg                        [L3]
    │
    ├── — Privacy ─────────────────────────────────────────────────────
    ├── Privacy-Telemetry.reg                             [L2]
    ├── Privacy-ActivityHistory.reg                       [L2]
    ├── Privacy-TailoredExperiences.reg                   [L1]
    ├── Privacy-StartMenuAds.reg                          [L1/L3]
    ├── Disable-Cortana.reg                               [L2]
    │
    ├── — System ──────────────────────────────────────────────────────
    ├── System-Netlogon.reg                               [L3]
    ├── System-WebDav.reg                                 [L3]
    │
    ├── — Scripts ─────────────────────────────────────────────────────
    ├── Set-UkraineTimezone.bat                           [L1]
    ├── Disable-W11Upgrade.ps1                            [L3]  Windows 10 only
    ├── Disable-DeliveryOptimization.ps1                  [L1]
    ├── Disable-NewsAndInterests.ps1                      [L1]
    ├── Disable-SysMain.ps1                               [L1]  SSD only
    ├── Disable-WindowsDefender.ps1                       [L1]
    ├── Disable-WindowsSearch.ps1                         [L1]
    ├── Enable-NetworkDiscoveryAndSharing.ps1             [L1]
    ├── Enable-StorageSense.ps1                           [L1]
    ├── Hide-MeetNowIcon.ps1                              [L1]
    ├── Hide-SearchBox.ps1                                [L1]
    ├── Remove-OneDriveStartup.ps1                        [L1]
    ├── Set-HighPerformancePower.ps1                      [L1]  Desktop only
    ├── Set-PasswordNeverExpires.ps1                      [L1]
    ├── Set-W11StartMenuLeft.ps1                          [L1]  Windows 11 only
    ├── Create-TempSymlink.ps1
    ├── Create-TotalCommanderDir.ps1
    │
    └── Undo\                      Manual rollback — NOT run by injector
        ├── (one rollback file per file above)
        ├── Explorer-ContextMenu-Tools-RemoveAll.reg
        └── readme.txt
```

---

## Block 3 — Module Descriptions

### Keyboard-Layouts.reg
Sets three keyboard input layouts: English US (primary), Russian, Ukrainian.  
**Level 1**: Settings → Time & Language → Language → Add a language. Order in the list determines switch order.  
Registry: `HKCU\Keyboard Layout\Preload` → `"1"="00000409"`, `"2"="00000419"`, `"3"="00000422"`  
Undo: restores English US only.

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
Shows system icons on the desktop: This PC, Control Panel, Network.  
**Level 1**: Settings → Personalization → Themes → Desktop icon settings.  
Registry: `HKCU\...\HideDesktopIcons\NewStartPanel` — icon GUIDs set to `dword:0` (show).  
Undo: sets all GUIDs to `dword:1` (hide — Windows 10 default).

Sets a solid black desktop background.  
**Level 1**: Settings → Personalization → Background → Solid color → black (#000000).  
Registry: `Control Panel\Desktop` → `Wallpaper=""`, `WallpaperStyle="0"`, `TileWallpaper="0"`; `Control Panel\Colors` → `Background="0 0 0"`  
Undo: resets background color to Windows 10 default blue (`0 78 152`). Wallpaper image path must be restored manually.

### Explorer-OpenWithNotepad.reg
Adds "Открыть с помощью Блокнота" (Open with Notepad) to the context menu of any file.  
**Level 3**: No GUI equivalent for adding context menu entries.  
Registry: `HKCR\*\shell\Открыть с помощью Блокнота\command` → `notepad.exe %1`  
Undo: removes the key.

### Explorer-RegisterDLL.reg
Adds Register and Unregister to the context menu of `.dll` files, and Register to `.ocx` files (via `regsvr32`).  
**Level 3**: No GUI equivalent.  
Registry: `HKCR\dllfile\Shell`, `HKCR\ocxfile\Shell`  
Undo: removes the added keys.

### Explorer-ContextMenu-\* (Tools submenu)
Nine files, each adding one item to a **Tools** submenu in the desktop background right-click menu. Sorted by filename prefix:

| # | Item | Action |
|---|------|--------|
| 1 | Управление компьютером | `mmc.exe compmgmt.msc` |
| 2 | Панель управления | `control.exe` |
| 3 | Диспетчер задач | `taskmgr` |
| 4 | Редактор реестра | `regedit` |
| 5 | Программы и компоненты | `control appwiz.cpl` |
| 6 | Система | `control.exe /name Microsoft.System` |
| 7 | PowerShell (Администратор) | PowerShell elevated via `Start-Process -Verb RunAs` |
| 8 | CMD (Администратор) | CMD elevated via `Start-Process -Verb RunAs` |
| 9 | Перегрузить реестр | `gpupdate /force` + `explorer.exe` restart |

**Level 3**: No GUI for adding context menu entries.  
Each Undo file removes only its own subkey. `Explorer-ContextMenu-Tools-RemoveAll.reg` removes the entire Tools submenu at once.

### Internet-Warnings.reg
Disables four Internet Settings warnings: certificate address mismatch, intranet zone transition, Windows authentication (NTLM/Kerberos), and form redirect.  
**Level 1**: Control Panel → Internet Options → Advanced tab → Security section.  
Registry: `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings` — four values set to 0.  
Undo: restores all to 1.

### Internet-LowRiskFiles.reg
Suppresses the "Open File — Security Warning" for common file types (.exe, .bat, .reg, .msi, .zip etc.). Disables the zone mark ("file from another computer") on downloaded files.  
**Level 2**: gpedit → User Config → Admin Templates → Windows Components → Attachment Manager.  
Undo: removes both registry keys.

### Policies-DisableLock.reg
Disables workstation lock via Win+L and Ctrl+Alt+Del → Lock.  
**Level 2**: gpedit → User Config → Admin Templates → System → Ctrl+Alt+Del Options → Remove Lock Computer → Enabled.  
Registry: `HKCU\...\Policies\System` → `DisableLockWorkstation=1`  
Undo: sets value to 0.

### Policies-NoHardwareTab.reg
Removes the "Suggest ways to finish setting up your device" notification after login.  
**Level 3**: No gpedit equivalent.  
Registry: `HKCU\...\Policies\Explorer` → `NoHardwareTab=1`  
Undo: sets value to 0.

### Privacy-Telemetry.reg
Sets `AllowTelemetry=0` in both the policy and config branches. Disables the DiagTrack and dmwappushservice services (`Start=4`).  
**Level 2**: gpedit → Computer Config → Admin Templates → Windows Components → Data Collection → Allow Telemetry → 0 (Security).  
Note: on Home/Pro the minimum effective value is 1 (Basic) — setting 0 still partially reduces data collection.  
Undo: restores AllowTelemetry=1, re-enables both services.

### Privacy-ActivityHistory.reg
Disables Activity History and Timeline (Win+Tab).  
**Level 2**: gpedit → Computer Config → Admin Templates → System → OS Policies → Allow publishing / upload of user activities → Disabled.  
Registry: `HKLM\SOFTWARE\Policies\Microsoft\Windows\System` — three keys set to 0.  
Undo: restores all to 1.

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

### Disable-Cortana.reg
Disables Cortana and web search in the Start menu search bar.  
**Level 2**: gpedit → Computer Config → Admin Templates → Windows Components → Search → Allow Cortana → Disabled.  
Registry: `HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search` — 5 keys.  
Undo: removes all five keys.

### System-Netlogon.reg
Removes the password expiry limit for Netlogon domain accounts.  
**Level 3**: No GUI or gpedit equivalent.  
Registry: `HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters` → `MaxPWAge`  
Default: 30 days → Changed: 0 (unlimited)  
Undo: restores 30 days.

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
Fixes Windows 10 version 22H2 as the target update version, blocking the Windows 11 upgrade offer. Security and quality updates continue normally. **Applied only on Windows 10** — skips automatically on Windows 11 (build ≥ 22000).  
**Level 3**: No gpedit equivalent on Home/Pro. Verify directly in regedit:
`HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` — three keys: `ProductVersion`, `TargetReleaseVersion`, `TargetReleaseVersionInfo`.  
Undo: removes the three policy keys, allowing Windows Update to offer Windows 11 again.

### Disable-DeliveryOptimization.ps1
Sets P2P mode to HTTP only (`DODownloadMode=0`) — disables uploading and downloading Windows updates to/from other PCs. Written to the standard config branch so the Settings toggle remains interactive.  
**Level 1**: Settings → Windows Update → Advanced options → Delivery Optimization → Allow downloads from other PCs → Off.  
Undo: sets DODownloadMode=3 (LAN), re-enables the DoSvc service.

### Disable-NewsAndInterests.ps1
Hides the News and Interests widget from the taskbar. Written to standard HKCU so the right-click taskbar menu remains interactive.  
**Level 1**: Right-click taskbar → News and interests → Turn off.  
Registry: `HKCU\...\Feeds` → `ShellFeedsTaskbarViewMode=2` (0=show, 1=icon only, 2=hide)  
Undo: sets value to 0.

### Disable-SysMain.ps1
Disables the SysMain (Superfetch) service **only if the system drive is an SSD**. On HDD Superfetch is useful and is left enabled. If disk type cannot be determined the service is left enabled. Detection uses `Get-PhysicalDisk` with a fallback to `MSFT_PhysicalDisk` WMI.  
**Level 1**: services.msc → SysMain → Startup type: Disabled → Stop.  
Undo: re-enables and starts the service.

### Disable-WindowsDefender.ps1
Disables all Defender components via `Set-MpPreference`: real-time monitoring, behavior monitoring, IOAV protection, network protection, PUA protection, controlled folder access, removable drive and archive scanning. Disables MAPS reporting and sample submission. Suppresses the Security Center notification toast. GUI toggles remain fully interactive.  
**Level 1**: Windows Security → Virus & threat protection → Virus & threat protection settings.  
⚠️ Real-time protection restores after reboot if **Tamper Protection** is on — disable it manually in Windows Security GUI first.  
Undo: re-enables all components.

### Disable-WindowsSearch.ps1
Stops and disables the WSearch service (file indexing). Win+S search still works without an index.  
**Level 1**: services.msc → Windows Search → Startup type: Disabled → Stop.  
Undo: re-enables and starts WSearch.

### Enable-NetworkDiscoveryAndSharing.ps1
Starts and sets to Automatic: FDResPub, SSDPSRV, upnphost, fdPHost, LanmanServer. Enables firewall rules for Network Discovery and File and Printer Sharing (via `Set-NetFirewallRule`, with `netsh` fallback for non-English locales).  
**Level 1**: Settings → Network → Advanced sharing settings → Turn on network discovery / Turn on file and printer sharing.  
Undo: sets all five services to Manual, disables the firewall rules.

### Enable-StorageSense.ps1
Enables Storage Sense: runs every 7 days, clears Recycle Bin files older than 14 days.  
**Level 1**: Settings → System → Storage → Storage Sense → turn on; "Configure Storage Sense or run it now" for the schedule.  
Undo: sets the enabled flag to 0.

### Hide-MeetNowIcon.ps1
Hides the Meet Now (video call) icon from the system tray.  
**Level 1**: Right-click the Meet Now icon in tray → Hide. To restore: right-click taskbar → "Show the Meet Now button".  
Registry: `HKCU\...\Policies\Explorer` → `HideSCAMeetNow=1`  
Undo: sets value to 0.

### Hide-SearchBox.ps1
Hides the search box from the taskbar. Win+S shortcut still works.  
**Level 1**: Right-click taskbar → Search → Hidden.  
Registry: `HKCU\...\Search` → `SearchboxTaskbarMode=0` (0=hidden, 1=icon, 2=full box)  
Undo: restores value to 2.

### Remove-OneDriveStartup.ps1
Removes OneDrive from startup (startup shortcut + Run registry key). OneDrive is not uninstalled.  
**Level 1**: Task Manager → Startup tab → Microsoft OneDrive → Disable.  
Undo: restores the Run key.

### Set-HighPerformancePower.ps1
Activates the "High Performance" power scheme. **Applied only on desktop PCs** — detected via `Win32_SystemEnclosure.ChassisTypes` (types 3,4,5,6,7,13,15,16). On laptops and tablets the script skips to preserve battery life.  
**Level 1**: Control Panel → Power Options → High performance.  
Undo: activates the Balanced scheme (GUID `381b4222-f694-41f0-9685-ff5bb260df2e`).

### Set-PasswordNeverExpires.ps1
Sets `PasswordNeverExpires=True` and `MustChangePassword=False` for all active local accounts. Applies `net accounts /maxpwage:unlimited` for the global policy. `MustChangePassword` is set via `net user <name> /logonpasswordchg:no` since `Set-LocalUser` does not expose this flag.  
**Level 1**: compmgmt.msc → Local Users and Groups → Users → right-click → Properties → uncheck "User must change password at next logon" / check "Password never expires".  
Undo: sets PasswordNeverExpires=False, restores maxpwage to 42 days.

### Set-W11StartMenuLeft.ps1
Moves the Start button to the left corner of the taskbar. **Applied only on Windows 11** (build ≥ 22000) — skips silently on Windows 10.  
**Level 1**: Settings → Personalization → Taskbar → Taskbar behaviors → Taskbar alignment: Left.  
Registry: `HKCU\...\Explorer\Advanced` → `TaskbarAl=0` (0=left, 1=center)  
Undo: sets TaskbarAl=1.

### Create-TempSymlink.ps1
Creates `C:\Тemp` (Т is Cyrillic — visually identical to Latin T) as a symbolic link to `%TEMP%` of the current user. Useful for software that hardcodes `C:\Temp`. Requires Administrator rights. If `C:\Тemp` already exists as a symlink it is replaced; if it is a real folder the script exits without changes.  
Undo: removes the symlink only.

### Create-TotalCommanderDir.ps1
Detects OS bitness and creates the Total Commander directory with Full Control for `BUILTIN\Users` (SID `S-1-5-32-545`, locale-independent):
- 64-bit: `C:\Program Files (x86)\Total Commander\`
- 32-bit: `C:\Program Files\Total Commander\`

Undo: removes the directory only if it is empty.
