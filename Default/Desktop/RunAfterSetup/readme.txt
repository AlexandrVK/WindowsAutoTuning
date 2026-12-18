RunAfterSetup — Windows 10/11 post-install configuration package.

All files in this folder are executed automatically by injector.cmd on first login.
Files in the Undo\ and Manual\ subfolders are NOT executed automatically.
To re-run all scripts manually at any time, launch Manual\Run-Manual.cmd.

Execution order by injector / Run-Manual:
  1. .bat / .cmd  (except injector.cmd and Run-Manual.cmd)
  2. .reg         (reg import)
  3. .ps1         (powershell -NoProfile -ExecutionPolicy Bypass)

DOCUMENTATION & PRIORITY RULE (inside each file, RU + EN):
  Level 1 — GUI: equivalent to user action in Windows Settings / Control Panel / services.msc
            and fully reversible in the GUI (no blocking Policies key).
  Level 2 — Policy (gpedit.msc / secpol.msc): written into Registry.pol + gpt.ini via
            Manual\LocalGpo.ps1 so policies genuinely appear and can be toggled in gpedit.msc
            (with automatic live-registry fallback on Windows Home).
  Level 3 — Direct registry/system command (no GUI or policy equivalent).
  Each file documents: Level, RU + EN GUI/gpedit paths, and before/after values.

Windows 10 / 11 compatibility:
  Set-W11StartMenuLeft.ps1 applies only on Windows 11 (build >= 22000).
  Disable-W11Upgrade.ps1   applies only on Windows 10 (blocks upgrade offer).
  Hide-MeetNowIcon.ps1     applies only on Windows 10 (skipped on Windows 11).
  Disable-NewsAndInterests.ps1 uses Level 1 GUI on Win 11 and Level 2 gpedit on Win 10.
