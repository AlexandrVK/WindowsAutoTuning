Undo folder — rollback scripts for every file in the package.

Files are NOT executed automatically by injector or Run-Manual.cmd.
Run manually to revert a specific setting.

CONTEXT MENU — Tools submenu:
  Explorer-ContextMenu-ComputerMgmt.reg   <- removes "Управление компьютером" from Tools
  Explorer-ContextMenu-ControlPanel.reg   <- removes "Панель управления" from Tools
  Explorer-ContextMenu-TaskMgr.reg        <- removes TaskMgr from Tools
  Explorer-ContextMenu-Regedit.reg        <- removes Regedit from Tools
  Explorer-ContextMenu-Programs.reg       <- removes Programs from Tools
  Explorer-ContextMenu-System.reg         <- removes System from Tools
  Explorer-ContextMenu-PowerShellAdmin.reg<- removes PowerShell from Tools
  Explorer-ContextMenu-CmdAdmin.reg       <- removes CMD from Tools
  Explorer-ContextMenu-ReloadRegistry.reg <- removes ReloadRegistry from Tools
  Explorer-ContextMenu-Tools-RemoveAll.reg<- removes entire Tools submenu at once

EXPLORER / DESKTOP:
  Explorer-DesktopIcons.reg               <- hides desktop icons (W10/W11 default)
  Explorer-ShortcutSuffix.reg             <- restores "- Shortcut" suffix
  Explorer-OpenWithNotepad.reg            <- removes "Open with Notepad"
  Explorer-RegisterDLL.reg                <- removes Register/Unregister DLL/OCX items

KEYBOARD:
  Keyboard-Layouts.ps1                    <- restores EN (en-US) only layout
  Keyboard-Toggle.reg                     <- restores Alt+Shift toggle

INTERNET:
  Internet-Warnings.reg                   <- restores IE/Internet Settings warnings
  Internet-LowRiskFiles.ps1               <- resets Attachment Manager policies (gpedit.msc -> Not Configured)

POLICIES:
  Policies-DisableLock.ps1                <- re-enables Win+L lock (gpedit.msc -> Not Configured)
  Policies-NoHardwareTab.reg              <- re-enables "Finish setting up your device" prompts

PRIVACY:
  Privacy-Telemetry.ps1                   <- resets telemetry policies in gpedit.msc, restores services & tasks
  Privacy-StartMenuAds.reg                <- re-enables Start Menu suggestions
  Privacy-ActivityHistory.ps1             <- resets Activity History policies (gpedit.msc -> Not Configured)
  Privacy-TailoredExperiences.reg         <- re-enables tailored experiences
  Disable-Cortana.ps1                     <- resets Cortana & Bing search policies (gpedit.msc -> Not Configured)

SYSTEM:
  System-WebDav.reg                       <- restores 50MB WebDav limit

SCRIPTS:
  Disable-W11Upgrade.ps1                  <- resets W11 upgrade policy (gpedit.msc -> Not Configured)
  Disable-UnusedServices.ps1              <- restores MapsBroker (Delayed Auto) and Fax (Manual)
  Set-HighPerformancePower.ps1            <- restores Balanced power scheme
  Set-PasswordNeverExpires.ps1            <- restores 42-day expiry & LimitBlankPasswordUse=1
  Set-UkraineTimezone.ps1                 <- sets Russian Standard Time (UTC+3)
  Set-W11StartMenuLeft.ps1                <- restores Start button to center (W11)
  Disable-SysMain.ps1                     <- re-enables SysMain unconditionally
  Disable-WindowsSearch.ps1               <- re-enables Windows Search
  Disable-WindowsDefender.ps1             <- re-enables Defender & notifications
  Disable-DeliveryOptimization.ps1        <- restores Delivery Optimization (Level 1 GUI, DownloadMode=1 LAN)
  Disable-NewsAndInterests.ps1            <- re-enables News and Interests (W10 gpedit) / Widgets (W11 GUI)
  Enable-NetworkDiscoveryAndSharing.ps1   <- disables network discovery (4 services + firewall)
  Enable-StorageSense.ps1                 <- disables Storage Sense
  Hide-MeetNowIcon.ps1                    <- resets Meet Now policy (gpedit.msc -> Not Configured)
  Hide-SearchBox.ps1                      <- restores search box on taskbar
  Unpin-TaskbarApps.ps1                   <- restores default pinned taskbar apps (Edge, Store / GUI)
  Remove-OneDriveStartup.ps1              <- re-enables OneDrive autostart (Run + StartupApproved)
  Create-TempSymlink.ps1                  <- removes C:\Тemp symlink
  Create-TotalCommanderDir.ps1            <- removes TC directory if empty
