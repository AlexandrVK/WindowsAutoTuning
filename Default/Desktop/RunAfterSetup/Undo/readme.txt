Undo folder — rollback scripts for every file in the package.

Files are NOT executed automatically by injector.
Run manually to revert a specific setting.

CONTEXT MENU — Tools submenu:
  Explorer-ContextMenu-ComputerMgmt.reg   <- removes "Управление" from Tools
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
  Explorer-BlackWallpaper.reg             <- restores default Windows wallpaper
  Explorer-DesktopIcons.reg               <- hides desktop icons (W10 default)
  Explorer-ShortcutSuffix.reg             <- restores "- Shortcut" suffix
  Explorer-OpenWithNotepad.reg            <- removes "Open with Notepad"
  Explorer-RegisterDLL.reg                <- removes Register/Unregister DLL items

KEYBOARD:
  Keyboard-Layouts.reg                    <- restores EN only layout
  Keyboard-Toggle.reg                     <- restores Alt+Shift toggle

INTERNET:
  Internet-Warnings.reg                   <- restores IE/browser warnings
  Internet-LowRiskFiles.reg               <- removes low risk file exceptions

POLICIES:
  Policies-DisableLock.reg                <- re-enables Win+L lock
  Policies-NoHardwareTab.reg              <- re-enables setup prompts

PRIVACY:
  Privacy-Telemetry.reg                   <- restores Basic telemetry level
  Privacy-StartMenuAds.reg                <- re-enables Start Menu suggestions
  Privacy-ActivityHistory.reg             <- re-enables Activity History
  Privacy-TailoredExperiences.reg         <- re-enables tailored experiences
  Disable-Cortana.reg                     <- re-enables Cortana

SYSTEM:
  System-Netlogon.reg                     <- restores 30-day Netlogon PW age
  System-WebDav.reg                       <- restores 50MB WebDav limit
  System-Timezone.reg                     <- sets Moscow timezone (UTC+3)
  Disable-W11Upgrade.reg                  <- removes W11 upgrade block

SCRIPTS:
  Set-HighPerformancePower.ps1            <- restores Balanced power scheme
  Set-PasswordNeverExpires.ps1            <- restores 42-day password expiry
  Set-UkraineTimezone.ps1                 <- sets Moscow timezone
  Set-W11StartMenuLeft.ps1                <- restores Start button to center (W11)
  Disable-SysMain.ps1                     <- re-enables SysMain unconditionally
  Disable-WindowsSearch.ps1               <- re-enables Windows Search
  Disable-WindowsDefender.ps1             <- re-enables Defender (limited)
  Disable-DeliveryOptimization.ps1        <- restores P2P delivery optimization
  Disable-NewsAndInterests.ps1            <- re-enables News and Interests
  Enable-NetworkDiscoveryAndSharing.ps1   <- disables network discovery
  Enable-StorageSense.ps1                 <- disables Storage Sense
  Hide-MeetNowIcon.ps1                    <- shows Meet Now icon
  Hide-SearchBox.ps1                      <- restores search box on taskbar
  Remove-OneDriveStartup.ps1              <- re-enables OneDrive autostart
  Create-TempSymlink.ps1                  <- removes C:\Тemp symlink
  Create-TotalCommanderDir.ps1            <- removes TC directory if empty
