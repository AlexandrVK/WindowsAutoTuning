RunAfterSetup — Windows 10/11 post-install configuration package.

All files in this folder are executed automatically by injector.cmd on first login.
Files in the Undo\ subfolder are NOT executed — run manually to revert a setting.

Execution order by injector:
  1. .bat / .cmd  (except injector.cmd itself)
  2. .reg         (regedit /s)
  3. gpupdate /force
  4. .ps1         (powershell -NoProfile -ExecutionPolicy Bypass)

DOCUMENTATION RULE (inside each file):
  Level 1 — setting can be changed via Windows GUI (Settings / Control Panel)
  Level 2 — setting maps to gpedit.msc policy (viewable/editable there)
  Level 3 — direct registry/system change (no GUI or gpedit equivalent)
  Each file contains: description, how to view/change manually, before/after values.

Windows 11: most settings work on both W10 and W11.
  Set-W11StartMenuLeft.ps1 applies only on Windows 11 (checks OS version).
  Disable-W11Upgrade.reg   applies only on Windows 10 (blocks upgrade offer).
