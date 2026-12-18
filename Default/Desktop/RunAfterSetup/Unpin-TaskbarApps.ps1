# Открепить от панели задач все закреплённые значки приложений, кроме «Проводника» (File Explorer)
# Unpin all pinned taskbar icons except File Explorer (works on any Windows 10/11 language)
#
# УРОВЕНЬ 1 / LEVEL 1 — GUI (полностью обратимо / fully reversible in GUI):
#   RU: ПКМ по каждому закреплённому значку на панели задач (кроме Проводника) -> «Открепить от панели задач»
#       Вернуть любой значок: Пуск -> ПКМ по приложению -> Дополнительно -> «Закрепить на панели задач»
#   EN: Right-click each pinned icon on the taskbar (except File Explorer) -> "Unpin from taskbar"
#       Restore any icon: Start -> Right-click app -> More -> "Pin to taskbar"
#
# Что изменено / What changed:
#   До / Before:    На панели задач закреплены Edge, Microsoft Store, Почта (Mail) и др. приложения по умолчанию
#   После / After:  Закреплён только «Проводник» (File Explorer / Microsoft.Windows.Explorer).
#   Механизм: вызывает стандартное действие оболочки (shell32.dll #5387 — локализованный «Открепить от панели задач»)
#   для всех .lnk в User Pinned\TaskBar (кроме Проводника) и всех закреплённых UWP/Edge-приложений в shell:AppsFolder.

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class TaskbarShellRes {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    private static extern IntPtr LoadLibraryEx(string lpFileName, IntPtr hFile, uint dwFlags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int LoadString(IntPtr hInstance, uint uID, StringBuilder lpBuffer, int nBufferMax);
    [DllImport("kernel32.dll")]
    private static extern bool FreeLibrary(IntPtr hModule);
    public static string GetString(string dll, uint id) {
        IntPtr h = LoadLibraryEx(dll, IntPtr.Zero, 2);
        if (h == IntPtr.Zero) return null;
        try {
            var sb = new StringBuilder(256);
            int n = LoadString(h, id, sb, sb.Capacity);
            return n > 0 ? sb.ToString() : null;
        } finally { FreeLibrary(h); }
    }
}
"@ -ErrorAction SilentlyContinue

# Локализованная строка «Открепить от панели задач» / "Unpin from taskbar" из shell32.dll (#5387)
$unpinLocalized = [TaskbarShellRes]::GetString("shell32.dll", 5387)
if ($unpinLocalized) { $unpinLocalized = $unpinLocalized -replace '&', '' }

function Test-IsUnpinVerb([string]$VerbName) {
    $clean = $VerbName -replace '&', ''
    if ($unpinLocalized -and $clean -ieq $unpinLocalized) { return $true }
    return ($clean -match 'Unpin from taskbar|Открепить от панели задач|Відкріпити від панелі завдань')
}

$shell = New-Object -ComObject Shell.Application
$wsh   = New-Object -ComObject WScript.Shell
$unpinnedCount = 0

# --- Проход 1: все закреплённые ярлыки (.lnk) в User Pinned\TaskBar, кроме Проводника ---
$pinDir = "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"
if (Test-Path $pinDir) {
    $nsPin = $shell.Namespace($pinDir)
    Get-ChildItem -Path $pinDir -Filter "*.lnk" -ErrorAction SilentlyContinue | ForEach-Object {
        $lnk = $_
        # Пропускаем Проводник (по имени файла или по целевому explorer.exe)
        if ($lnk.Name -ieq "File Explorer.lnk" -or $lnk.Name -ieq "Windows Explorer.lnk") { return }
        try {
            $sc = $wsh.CreateShortcut($lnk.FullName)
            if ($sc.TargetPath -match '(^|\\)explorer\.exe$') { return }
        } catch { }

        $item = $nsPin.ParseName($lnk.Name)
        if ($item) {
            foreach ($verb in $item.Verbs()) {
                if (Test-IsUnpinVerb $verb.Name) {
                    $verb.DoIt()
                    $unpinnedCount++
                    Write-Host "Unpinned shortcut: $($lnk.BaseName)"
                    break
                }
            }
        }
    }
}

# --- Проход 2: все закреплённые UWP / Store / Edge приложения в shell:AppsFolder, кроме Проводника ---
$appsNs = $shell.Namespace('shell:::{4234d49b-0245-4df3-b780-3893943456e1}')
if ($appsNs) {
    foreach ($item in $appsNs.Items()) {
        $p = "$($item.Path)"
        if ($p -ieq "Microsoft.Windows.Explorer") { continue }
        # Фильтруем UWP/MSIX (содержат '!') и Edge — работает за ~2-4 сек без зависания на Win32-расширениях
        if ($p -like '*!*' -or $p -like '*Edge*') {
            foreach ($verb in $item.Verbs()) {
                if (Test-IsUnpinVerb $verb.Name) {
                    $verb.DoIt()
                    $unpinnedCount++
                    Write-Host "Unpinned app: $($item.Name) ($p)"
                    break
                }
            }
        }
    }
}

[System.Runtime.InteropServices.Marshal]::ReleaseComObject($wsh)   | Out-Null
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell) | Out-Null

Write-Host "Taskbar cleanup complete (unpinned $unpinnedCount items; File Explorer kept)."
